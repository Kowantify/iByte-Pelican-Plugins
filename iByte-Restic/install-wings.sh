#!/usr/bin/env bash
# Public, unattended Wings + Restic installer. No git clone, gh, or GitHub login.
set -Eeuo pipefail
umask 077
REPOSITORY=Kowantify/iByte-Pelican-Plugins
SERVICE=wings
CONFIG=/etc/pelican/config.yml
ADDON_CONFIG=/etc/pelican/ibyte-restic.json
STATE=/var/lib/ibyte-restic-installer
CACHE=/var/cache/ibyte-restic
BIN=/usr/local/bin/wings
HELPER=/opt/ibyte-restic/node-tool
UNIT=/etc/systemd/system/wings.service
FIXTURE_ROOT=${IBYTE_WINGS_FIXTURE_ROOT:-}
if [[ -n $FIXTURE_ROOT ]]; then
 [[ $FIXTURE_ROOT == /* && $FIXTURE_ROOT != / ]] || { echo 'Invalid fixture root.' >&2; exit 1; }
 CONFIG="$FIXTURE_ROOT$CONFIG"; ADDON_CONFIG="$FIXTURE_ROOT$ADDON_CONFIG"
 STATE="$FIXTURE_ROOT$STATE"; CACHE="$FIXTURE_ROOT$CACHE"; BIN="$FIXTURE_ROOT$BIN"
 HELPER="$FIXTURE_ROOT$HELPER"; UNIT="$FIXTURE_ROOT$UNIT"
fi
NODE_ID=
BUILD_ONLY=0
ROLLBACK=0
SOURCE_DIR=
OUTPUT=
while (($#)); do
 case "$1" in
  --node-id) NODE_ID=${2:?}; shift 2;;
  --build-only) BUILD_ONLY=1; shift;;
  --source-dir) SOURCE_DIR=${2:?}; shift 2;;
  --output) OUTPUT=${2:?}; shift 2;;
  --rollback) ROLLBACK=1; shift;;
  --help) echo 'Usage: sudo bash install-wings.sh [--node-id NUMBER] [--rollback]'; echo 'Build only: bash install-wings.sh --build-only [--source-dir PATH] [--output PATH]'; exit 0;;
  *) echo "Unknown option: $1" >&2; exit 1;;
 esac
done
die(){ echo "ERROR: $*" >&2; exit 1; }
[[ -z $SOURCE_DIR && -z $OUTPUT || $BUILD_ONLY == 1 ]] || die 'Source/output options require --build-only.'
if [[ $BUILD_ONLY == 1 && -n $OUTPUT ]]; then
 install -d -m 0700 "$OUTPUT"
 STATE=$(cd -- "$OUTPUT" && pwd)
 CACHE="$STATE/cache"
fi
[[ $EUID == 0 || -n $FIXTURE_ROOT || $BUILD_ONLY == 1 ]] || die 'Run with sudo bash install-wings.sh.'
[[ $(uname -s) == Linux ]] || die 'Linux is required.'
case $(uname -m) in x86_64) ARCH=amd64;; aarch64|arm64) ARCH=arm64;; *) die 'Unsupported CPU architecture.';; esac
missing=()
for tool in curl git jq tar gzip; do command -v "$tool" >/dev/null || missing+=("$tool"); done
if ((${#missing[@]})); then
 if [[ $EUID == 0 ]] && command -v apt-get >/dev/null; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq --no-install-recommends ca-certificates "${missing[@]}"
 else die "Install these prerequisites first: ${missing[*]}"; fi
fi
for tool in sha256sum install mv mktemp flock readlink sort awk sed; do command -v "$tool" >/dev/null || die "Missing prerequisite: $tool"; done
[[ ! -L $STATE && ! -L $CACHE && ! -L $BIN && ! -L $CONFIG && ! -L $ADDON_CONFIG ]] || die 'Installer paths must not be symlinks.'
install -d -m 0700 "$STATE" "$CACHE"
exec 9>"$STATE/installer.lock"
flock -n 9 || die 'Another Wings installation is already running.'
SYSTEMD=0
if [[ -n $FIXTURE_ROOT ]]; then
 [[ $(command -v systemctl) == "$FIXTURE_ROOT/mock/systemctl" ]] || die 'Fixture mode requires the fixture systemctl shim.'
fi
if [[ $BUILD_ONLY == 0 ]] && command -v systemctl >/dev/null && [[ -d /run/systemd/system || -n $FIXTURE_ROOT ]]; then
 SYSTEMD=1
 exec_start=$(systemctl show "$SERVICE" --property=ExecStart --value 2>/dev/null || true)
 if [[ -n $exec_start ]]; then
  [[ $exec_start =~ path=([^\ \;]+) ]] || die 'Cannot identify the Wings service executable.'
  BIN=${BASH_REMATCH[1]}
  [[ $BIN == /* && ! -L $BIN ]] || die 'Unsafe Wings service executable.'
  [[ $exec_start != *--config* || $exec_start == *"--config $CONFIG"* || $exec_start == *"--config=$CONFIG"* ]] || die 'This service uses a custom config; preserve it and update the installer CONFIG setting.'
 fi
fi
sha(){ sha256sum "$1" | awk '{print $1}'; }
atomic_install(){ local staged; staged=$(mktemp "$(dirname "$2")/.ibyte-update.XXXXXX"); install -m "$3" "$1" "$staged"; mv -f -- "$staged" "$2"; }
if [[ $ROLLBACK == 1 ]]; then
 [[ -f $STATE/previous && -f $STATE/previous.sha256 && -f $STATE/installed.sha256 && -f $BIN ]] || die 'No verified previous Wings installation is available.'
 [[ $(sha "$STATE/previous") == "$(cat "$STATE/previous.sha256")" && $(sha "$BIN") == "$(cat "$STATE/installed.sha256")" ]] || die 'Rollback or current binary changed; preserving both.'
 atomic_install "$STATE/previous" "$BIN" 0755
 [[ ! -f $STATE/previous-node-tool ]] || atomic_install "$STATE/previous-node-tool" "$HELPER" 0700
 sha "$BIN" > "$STATE/installed.sha256"
 [[ $SYSTEMD == 0 || ! -f $CONFIG ]] || systemctl restart "$SERVICE"
 echo 'Previous Wings restored. Restic configuration, keys and repositories preserved.'
 exit 0
fi
WORK=$(mktemp -d "$STATE/latest-build.XXXXXX")
[[ $WORK == "$STATE"/latest-build.* ]] || die 'Unsafe build directory.'
DEPLOYING=0
WAS_ACTIVE=0
HELPER_REPLACED=0
cleanup(){
 local result=$?
 trap - EXIT
 if [[ $result != 0 && $HELPER_REPLACED == 1 && -f $WORK/helper-before ]]; then
  atomic_install "$WORK/helper-before" "$HELPER" 0700
 fi
 if [[ $result != 0 && $DEPLOYING == 1 && -f $STATE/previous ]]; then
  atomic_install "$STATE/previous" "$BIN" 0755
  [[ ! -f $STATE/previous-node-tool ]] || atomic_install "$STATE/previous-node-tool" "$HELPER" 0700
  if [[ $SYSTEMD == 1 ]]; then
   if [[ $WAS_ACTIVE == 1 ]]; then systemctl restart "$SERVICE" || true; else systemctl stop "$SERVICE" || true; fi
  fi
  echo 'Installation failed; the previous Wings binary was restored.' >&2
 fi
 rm -rf -- "$WORK"
 exit "$result"
}
trap cleanup EXIT
download(){
 # --disable ignores ~/.curlrc. No credentials, credential helpers or auth prompts.
 curl --disable --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 600 --max-filesize 268435456 "$1" --output "$2" || die "Public download failed: $1. Check the URL or GitHub rate limit; no GitHub login is required."
}
api(){ download "https://api.github.com/$1" "$2"; }
commit(){ local result; result=$(jq -er '.sha | select(test("^[a-f0-9]{40}$"))' "$1") || die 'GitHub did not return a valid source commit.'; printf '%s' "$result"; }
archive(){ install -d -m 0700 "$3"; download "https://codeload.github.com/$1/tar.gz/$2" "$WORK/source.tar.gz"; tar --extract --gzip --file "$WORK/source.tar.gz" --directory "$3" --strip-components=1 --no-same-owner; }
echo '1/3 Downloading latest published Wings and your public Restic patch...'
api repos/pelican/wings/releases/latest "$WORK/wings-release.json"
WINGS_TAG=$(jq -er 'select(.draft == false and .prerelease == false) | .tag_name' "$WORK/wings-release.json") || die 'No published non-prerelease Wings release is available.'
[[ $WINGS_TAG =~ ^v[0-9]+\.[0-9]+\.[0-9]+([.+-][a-zA-Z0-9.-]+)?$ ]] || die 'Unexpected upstream Wings tag.'
api "repos/pelican/wings/commits/$WINGS_TAG" "$WORK/wings-commit.json"
WINGS_SHA=$(commit "$WORK/wings-commit.json")
archive pelican/wings "$WINGS_SHA" "$WORK/wings"
if [[ -n $SOURCE_DIR ]]; then
 PATCH_ROOT=$(cd -- "$SOURCE_DIR" && pwd)
 PATCH_SHA=local-working-tree
else
 api "repos/$REPOSITORY/commits/main" "$WORK/patch-commit.json"
 PATCH_SHA=$(commit "$WORK/patch-commit.json")
 archive "$REPOSITORY" "$PATCH_SHA" "$WORK/patch"
 PATCH_ROOT="$WORK/patch/iByte-Restic"
fi
[[ -f $PATCH_ROOT/wings-addon/ibyte/restic/routes_linux.go ]] || die 'Public repository does not contain the Restic Wings addon.'
ADDON_VERSION=$(awk -F '"' '/^const Version = / {print $2}' "$PATCH_ROOT/wings-addon/ibyte/restic/engine/engine.go")
[[ $ADDON_VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+([.+-][a-zA-Z0-9.-]+)?$ ]] || die 'Unexpected addon version.'
# All git operations below are local patch application. Dependencies cannot prompt.
export GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=Never GIT_ASKPASS=/bin/false SSH_ASKPASS=/bin/false
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
git -C "$WORK/wings" init --quiet
APPLIED=0
for patch in "$PATCH_ROOT/wings-addon/patches/pelican-wings-restic.patch" "$PATCH_ROOT"/wings-addon/patches/pelican-wings-v*.patch; do
 [[ -f $patch && $patch != *-security-deps.patch ]] || continue
 if git -C "$WORK/wings" apply --check "$patch" >/dev/null 2>&1; then
  git -C "$WORK/wings" apply "$patch"
  APPLIED=1
  break
 fi
done
[[ $APPLIED == 1 ]] || die 'The latest Wings source changed its routing contract; the Restic patch needs updating. Existing Wings was not changed.'
install -d -m 0700 "$WORK/wings/ibyte/restic" "$WORK/wings/ibyte/cmd"
cp -R "$PATCH_ROOT/wings-addon/ibyte/restic/." "$WORK/wings/ibyte/restic/"
cp -R "$PATCH_ROOT/wings-addon/cmd/." "$WORK/wings/ibyte/cmd/"
download 'https://go.dev/dl/?mode=json' "$WORK/go-releases.json"
GO_FILE=$(jq -er --arg arch "$ARCH" '[.[] | select(.stable == true) | .files[] | select(.os == "linux" and .arch == $arch and .kind == "archive")][0] | .filename' "$WORK/go-releases.json")
GO_SHA=$(jq -er --arg file "$GO_FILE" '.[] | .files[] | select(.filename == $file) | .sha256' "$WORK/go-releases.json")
[[ $GO_FILE =~ ^go[0-9]+\.[0-9]+\.[0-9]+\.linux-(amd64|arm64)\.tar\.gz$ && $GO_SHA =~ ^[a-f0-9]{64}$ ]] || die 'Unexpected Go download metadata.'
GO_DIR="$CACHE/${GO_FILE%.tar.gz}"
if [[ ! -x $GO_DIR/go/bin/go ]]; then
 download "https://go.dev/dl/$GO_FILE" "$WORK/go.tar.gz"
 [[ $(sha "$WORK/go.tar.gz") == "$GO_SHA" ]] || die 'Go archive checksum mismatch.'
 install -d -m 0700 "$GO_DIR"
 tar -xzf "$WORK/go.tar.gz" -C "$GO_DIR" --no-same-owner
fi
GO="$GO_DIR/go/bin/go"
export GOCACHE="$CACHE/build" GOMODCACHE="$CACHE/modules" GOTOOLCHAIN=local CGO_ENABLED=0 GOMAXPROCS=2 GOENV=off GOOS=linux GOARCH="$ARCH"
export GOPROXY=https://proxy.golang.org,direct GOSUMDB=sum.golang.org GOPRIVATE= GONOSUMDB= GONOPROXY=
echo "2/3 Applying Restic and building Wings $WINGS_TAG..."
build(){ if ! nice -n 10 "$GO" "$@" >> "$STATE/latest-build.log" 2>&1; then tail -n 25 "$STATE/latest-build.log" >&2; die 'Build failed; existing Wings was not changed.'; fi; }
: > "$STATE/latest-build.log"
cd "$WORK/wings"
net_version=$("$GO" list -m -f '{{.Version}}' golang.org/x/net)
if [[ $(printf '%s\n' "$net_version" v0.60.0 | sort -V | head -n 1) != v0.60.0 ]]; then
 "$GO" mod edit -require=golang.org/x/net@v0.60.0
 "$GO" mod download golang.org/x/net@v0.60.0
fi
build build -p 2 -mod=readonly -trimpath -buildvcs=false -ldflags="-s -w -X github.com/pelican/wings/system.Version=${WINGS_TAG#v}+ibyte.$ADDON_VERSION" -o "$WORK/wings-bin" .
build build -p 2 -mod=readonly -trimpath -buildvcs=false -ldflags='-s -w' -o "$WORK/node-tool" ./ibyte/cmd/node-tool
"$WORK/wings-bin" version | grep -F "${WINGS_TAG#v}+ibyte.$ADDON_VERSION" >/dev/null || die 'Built binary version check failed.'
if [[ $BUILD_ONLY == 1 ]]; then
 install -m 0700 "$WORK/wings-bin" "$STATE/wings-built"
 install -m 0700 "$WORK/node-tool" "$STATE/node-tool-built"
 prepared=$(mktemp -d "$STATE/source.XXXXXX")
 cp -R "$WORK/wings/." "$prepared/"
 jq -n --arg tag "$WINGS_TAG" --arg wings "$WINGS_SHA" --arg patch "$PATCH_SHA" --arg addon "$ADDON_VERSION" --arg source "$prepared" --arg sha "$(sha "$WORK/wings-bin")" '{wings_tag:$tag,wings_commit:$wings,patch_source:$patch,source_dir:$source,addon_version:$addon,sha256:$sha}' > "$STATE/build.json"
 echo "Build verified: $WINGS_TAG + Restic $ADDON_VERSION. Running Wings was not changed."
 exit 0
fi
RESTIC_BIN="${FIXTURE_ROOT}/opt/ibyte-restic/restic"
if [[ -f $ADDON_CONFIG ]]; then
 RESTIC_BIN=$(jq -er '.binary | select(startswith("/"))' "$ADDON_CONFIG")
fi
if [[ ! -f $RESTIC_BIN ]]; then
 api repos/restic/restic/commits/v0.19.1 "$WORK/restic-commit.json"
 archive restic/restic "$(commit "$WORK/restic-commit.json")" "$WORK/restic"
 git -C "$WORK/restic" init --quiet
 git -C "$WORK/restic" apply "$PATCH_ROOT/restic-runtime/patches/v0.19.1-security-deps.patch"
 cd "$WORK/restic"
 build build -p 2 -mod=readonly -trimpath -buildvcs=false -tags=disable_grpc_modules -ldflags='-s -w -X github.com/restic/restic/internal/global.Version=0.19.1' -o "$WORK/restic-bin" ./cmd/restic
 install -d -m 0700 "$(dirname "$RESTIC_BIN")"
 atomic_install "$WORK/restic-bin" "$RESTIC_BIN" 0700
fi
if [[ -f $CONFIG && ! -f $ADDON_CONFIG && -n $NODE_ID ]]; then
 [[ $NODE_ID =~ ^[1-9][0-9]*$ ]] || die 'Node ID must be a positive number.'
 "$WORK/node-tool" --mode configure --yes --node-id "$NODE_ID" --config "$CONFIG" --addon "$ADDON_CONFIG"
fi
if [[ -f $CONFIG && -f $ADDON_CONFIG ]]; then
 "$WORK/node-tool" --mode preflight --config "$CONFIG" --addon "$ADDON_CONFIG"
 # New helpers check durable active work without contacting or changing Wings.
 if grep -q 'upgrade-check' "$PATCH_ROOT/wings-addon/cmd/node-tool/main.go"; then
  "$WORK/node-tool" --mode upgrade-check --config "$CONFIG" --addon "$ADDON_CONFIG"
 fi
fi
install -d -m 0755 "$(dirname "$BIN")"
install -d -m 0700 "$(dirname "$HELPER")"
CHANGED=1
if [[ -f $BIN && $(sha "$BIN") == "$(sha "$WORK/wings-bin")" ]]; then CHANGED=0; fi
if [[ -f $BIN && $CHANGED == 1 ]]; then
 [[ ! -L $BIN ]] || die 'Refusing to replace a symlinked daemon.'
 if [[ ! -f $STATE/original ]]; then install -m 0700 "$BIN" "$STATE/original"; sha "$BIN" > "$STATE/original.sha256"; fi
 install -m 0700 "$BIN" "$STATE/previous"
 sha "$BIN" > "$STATE/previous.sha256"
fi
if [[ -f $HELPER ]]; then
 install -m 0700 "$HELPER" "$WORK/helper-before"
 [[ $CHANGED == 0 ]] || install -m 0700 "$HELPER" "$STATE/previous-node-tool"
fi
if [[ $SYSTEMD == 1 ]]; then systemctl is-active --quiet "$SERVICE" && WAS_ACTIVE=1 || true; fi
DEPLOYING=$CHANGED
[[ $CHANGED == 0 ]] || atomic_install "$WORK/wings-bin" "$BIN" 0755
atomic_install "$WORK/node-tool" "$HELPER" 0700
HELPER_REPLACED=1
if [[ $SYSTEMD == 1 && $(systemctl show "$SERVICE" --property=LoadState --value) == not-found ]]; then
 install -d -m 0750 "$(dirname "$CONFIG")" "$(dirname "$UNIT")"
 cat > "$UNIT" <<UNIT
[Unit]
Description=Pelican Wings
After=docker.service
Requires=docker.service
ConditionPathExists=$CONFIG
[Service]
User=root
WorkingDirectory=$(dirname "$CONFIG")
ExecStart=$BIN
Restart=on-failure
RestartSec=5
LimitNOFILE=4096
[Install]
WantedBy=multi-user.target
UNIT
 systemctl daemon-reload
 systemctl enable "$SERVICE" >/dev/null
fi
echo '3/3 Verifying installation...'
"$BIN" version | grep -F "${WINGS_TAG#v}+ibyte.$ADDON_VERSION" >/dev/null
if [[ $SYSTEMD == 1 && -f $CONFIG && -f $ADDON_CONFIG ]]; then
 if [[ $CHANGED == 1 ]]; then systemctl restart "$SERVICE"; else systemctl start "$SERVICE"; fi
 healthy=0
 for attempt in {1..90}; do
  if "$HELPER" --mode health --config "$CONFIG" --addon "$ADDON_CONFIG" > "$WORK/health.log" 2>&1; then healthy=1; break; fi
  sleep 2
 done
 [[ $healthy == 1 ]] || { cat "$WORK/health.log" >&2; die 'The patched daemon did not pass authenticated health checks.'; }
 systemctl is-active --quiet "$SERVICE"
fi
sha "$BIN" > "$STATE/installed.sha256"
jq -n --arg tag "$WINGS_TAG" --arg wings "$WINGS_SHA" --arg patch "$PATCH_SHA" --arg addon "$ADDON_VERSION" --arg sha "$(sha "$BIN")" '{wings_tag:$tag,wings_commit:$wings,patch_commit:$patch,addon_version:$addon,sha256:$sha}' > "$STATE/latest-release.json"
DEPLOYING=0
echo "Installed and verified: Wings $WINGS_TAG + Restic $ADDON_VERSION."
if [[ ! -f $CONFIG ]]; then
 echo 'Fresh installation: add this node’s normal Panel configuration to /etc/pelican/config.yml, then run again with --node-id NUMBER.'
elif [[ ! -f $ADDON_CONFIG ]]; then
 echo 'Fresh Restic setup: run again with --node-id NUMBER to create the private profile. Existing profiles never need this option.'
fi
