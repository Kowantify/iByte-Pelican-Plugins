#!/usr/bin/env bash
# Disposable source/download/systemd fixtures; never touch a real node service.
set -euo pipefail
PROJECT=$(cd -- "$(dirname -- "$0")/.." && pwd)
mkdir -p "$PROJECT/.build"
FIXTURE=$(mktemp -d "$PROJECT/.build/latest-installer-test.XXXXXX")
[[ $FIXTURE == "$PROJECT"/.build/latest-installer-test.* ]] || exit 1
trap 'rm -rf -- "$FIXTURE"' EXIT
export IBYTE_WINGS_FIXTURE_ROOT="$FIXTURE"
export FIXTURE
mkdir -p "$FIXTURE/mock" "$FIXTURE/archives" "$FIXTURE/seed/wings" "$FIXTURE/seed/restic" "$FIXTURE/seed/patch/iByte-Restic/wings-addon/ibyte/restic/engine" "$FIXTURE/seed/patch/iByte-Restic/wings-addon/cmd/node-tool" "$FIXTURE/seed/patch/iByte-Restic/wings-addon/patches" "$FIXTURE/seed/patch/iByte-Restic/restic-runtime/patches" "$FIXTURE/seed/go/go/bin"
printf 'before\n' > "$FIXTURE/seed/wings/router.txt"
printf 'before\n' > "$FIXTURE/seed/restic/runtime.txt"
printf 'const Version = "3.0.0-preview.2"\n' > "$FIXTURE/seed/patch/iByte-Restic/wings-addon/ibyte/restic/engine/engine.go"
touch "$FIXTURE/seed/patch/iByte-Restic/wings-addon/ibyte/restic/routes_linux.go"
echo upgrade-check > "$FIXTURE/seed/patch/iByte-Restic/wings-addon/cmd/node-tool/main.go"
cat > "$FIXTURE/seed/patch/iByte-Restic/wings-addon/patches/pelican-wings-restic.patch" <<'PATCH'
diff --git a/router.txt b/router.txt
--- a/router.txt
+++ b/router.txt
@@ -1 +1 @@
-before
+patched
PATCH
sed s/router.txt/runtime.txt/g "$FIXTURE/seed/patch/iByte-Restic/wings-addon/patches/pelican-wings-restic.patch" > "$FIXTURE/seed/patch/iByte-Restic/restic-runtime/patches/v0.19.1-security-deps.patch"
cat > "$FIXTURE/seed/go/go/bin/go" <<'GO'
#!/usr/bin/env bash
set -eu
case "$1" in
 list) echo v0.63.0; exit 0;;
 mod) exit 0;;
 build) output=; while (($#)); do if [[ $1 == -o ]]; then output=$2; shift 2; else shift; fi; done;;
 *) exit 1;;
esac
case "$output" in
 *wings-bin)
  printf '#!/usr/bin/env bash\necho "wings %s+ibyte.3.0.0-preview.2"\n' "${TEST_TAG#v}" > "$output";;
 *node-tool)
  cat > "$output" <<'HELPER'
#!/usr/bin/env bash
case "$*" in
 *'--mode health'*) [[ ${FAIL_HEALTH:-0} == 0 ]];;
 *'--mode upgrade-check'*) [[ ${BUSY:-0} == 0 ]];;
 *) exit 0;;
esac
HELPER
  ;;
 *restic-bin) printf '#!/usr/bin/env bash\necho "restic 0.19.1 fixture"\n' > "$output";;
 *) exit 1;;
esac
chmod +x "$output"
GO
chmod +x "$FIXTURE/seed/go/go/bin/go"
tar -czf "$FIXTURE/archives/wings.tgz" -C "$FIXTURE/seed" wings
tar -czf "$FIXTURE/archives/restic.tgz" -C "$FIXTURE/seed" restic
tar -czf "$FIXTURE/archives/patch.tgz" -C "$FIXTURE/seed" patch
tar -czf "$FIXTURE/archives/go.tgz" -C "$FIXTURE/seed/go" go
cat > "$FIXTURE/mock/curl" <<'CURL'
#!/usr/bin/env bash
set -eu
[[ $1 == --disable ]] || exit 91
[[ ${FAIL_DOWNLOAD:-0} == 0 ]] || exit 22
url= output=
while (($#)); do
 case "$1" in
  --output) output=$2; shift 2;;
  --proto|--proto-redir|--connect-timeout|--max-time|--max-filesize) shift 2;;
  https://*) url=$1; shift;;
  *) shift;;
 esac
done
echo "$url" >> "$FIXTURE/downloads"
case "$url" in
 https://api.github.com/repos/pelican/wings/releases/latest) printf '{"tag_name":"%s","draft":false,"prerelease":false}' "$TEST_TAG" > "$output";;
 https://api.github.com/repos/pelican/wings/commits/*) echo '{"sha":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}' > "$output";;
 https://api.github.com/repos/Kowantify/iByte-Pelican-Plugins/commits/main) echo '{"sha":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"}' > "$output";;
 https://api.github.com/repos/restic/restic/commits/v0.19.1) echo '{"sha":"cccccccccccccccccccccccccccccccccccccccc"}' > "$output";;
 https://codeload.github.com/pelican/wings/tar.gz/*) cp "$FIXTURE/archives/wings.tgz" "$output";;
 https://codeload.github.com/Kowantify/iByte-Pelican-Plugins/tar.gz/*) cp "$FIXTURE/archives/patch.tgz" "$output";;
 https://codeload.github.com/restic/restic/tar.gz/*) cp "$FIXTURE/archives/restic.tgz" "$output";;
 'https://go.dev/dl/?mode=json') digest=$(sha256sum "$FIXTURE/archives/go.tgz" | awk '{print $1}'); printf '[{"stable":true,"files":[{"os":"linux","arch":"amd64","kind":"archive","filename":"go1.27.4.linux-amd64.tar.gz","sha256":"%s"}]}]' "$digest" > "$output";;
 https://go.dev/dl/go1.27.4.linux-amd64.tar.gz) cp "$FIXTURE/archives/go.tgz" "$output";;
 *) exit 92;;
esac
CURL
cat > "$FIXTURE/mock/systemctl" <<'SYSTEMD'
#!/usr/bin/env bash
set -eu
echo "$*" >> "$FIXTURE/service-calls"
case "$1" in
 show)
  case "$*" in
   *--property=ExecStart*) [[ ! -f $FIXTURE/etc/systemd/system/wings.service ]] || printf '{ path=%s ; argv[]=%s ; }\n' "$FIXTURE/usr/local/bin/wings" "$FIXTURE/usr/local/bin/wings";;
   *--property=LoadState*) if [[ -f $FIXTURE/etc/systemd/system/wings.service ]]; then echo loaded; else echo not-found; fi;;
  esac;;
 is-active) [[ -f $FIXTURE/active ]];;
 restart|start) touch "$FIXTURE/active";;
 stop) rm -f "$FIXTURE/active";;
 daemon-reload|enable) :;;
 *) exit 93;;
esac
SYSTEMD
cat > "$FIXTURE/mock/sleep" <<'SLEEP'
#!/usr/bin/env bash
exit 0
SLEEP
chmod +x "$FIXTURE/mock/"*
export PATH="$FIXTURE/mock:$PATH"
export TEST_TAG=v1.2.3
run(){ bash "$PROJECT/install-wings.sh" > "$FIXTURE/output" 2>&1; }
must_fail(){ if run; then cat "$FIXTURE/output"; echo 'Expected installer failure' >&2; exit 1; fi; }
run
test -x "$FIXTURE/usr/local/bin/wings"
test -x "$FIXTURE/opt/ibyte-restic/restic"
test -f "$FIXTURE/etc/systemd/system/wings.service"
test ! -f "$FIXTURE/active"
"$FIXTURE/usr/local/bin/wings" version | grep -q 1.2.3
echo 'PASS: fresh installation needs no existing Wings binary, service or config'
mkdir -p "$FIXTURE/etc/pelican"
echo 'preserve-native-config' > "$FIXTURE/etc/pelican/config.yml"
jq -n --arg binary "$FIXTURE/opt/ibyte-restic/restic" '{binary:$binary}' > "$FIXTURE/etc/pelican/ibyte-restic.json"
profile_hash=$(sha256sum "$FIXTURE/etc/pelican/ibyte-restic.json")
export TEST_TAG=v1.2.4
run
test -f "$FIXTURE/active"
"$FIXTURE/usr/local/bin/wings" version | grep -q 1.2.4
test "$(sha256sum "$FIXTURE/etc/pelican/ibyte-restic.json")" = "$profile_hash"
echo 'PASS: stopped node starts with the latest release and preserves its Restic profile'
previous_hash=$(sha256sum "$FIXTURE/var/lib/ibyte-restic-installer/previous")
run
test "$(sha256sum "$FIXTURE/var/lib/ibyte-restic-installer/previous")" = "$previous_hash"
echo 'PASS: repeat installation retains the real previous daemon for rollback'
export TEST_TAG=v1.2.5 FAIL_HEALTH=1
must_fail
"$FIXTURE/usr/local/bin/wings" version | grep -q 1.2.4
unset FAIL_HEALTH
echo 'PASS: failed authenticated health restores the previous running daemon'
export FAIL_DOWNLOAD=1
must_fail
"$FIXTURE/usr/local/bin/wings" version | grep -q 1.2.4
grep -q 'no GitHub login is required' "$FIXTURE/output"
unset FAIL_DOWNLOAD
echo 'PASS: failed public download never prompts or replaces Wings'
export BUSY=1
must_fail
"$FIXTURE/usr/local/bin/wings" version | grep -q 1.2.4
unset BUSY
echo 'PASS: active Restic work blocks replacement before the daemon is changed'
service_hash=$(sha256sum "$FIXTURE/service-calls")
daemon_hash=$(sha256sum "$FIXTURE/usr/local/bin/wings")
bash "$PROJECT/install-wings.sh" --build-only --source-dir "$FIXTURE/seed/patch/iByte-Restic" --output "$FIXTURE/developer-build" > "$FIXTURE/output" 2>&1
test -x "$FIXTURE/developer-build/wings-built"
test -x "$FIXTURE/developer-build/node-tool-built"
test -f "$FIXTURE/developer-build/build.json"
test "$(jq -r .patch_source "$FIXTURE/developer-build/build.json")" = local-working-tree
test -f "$(jq -r .source_dir "$FIXTURE/developer-build/build.json")/router.txt"
test "$(sha256sum "$FIXTURE/service-calls")" = "$service_hash"
test "$(sha256sum "$FIXTURE/usr/local/bin/wings")" = "$daemon_hash"
echo 'PASS: local developer build shares latest source path without service or daemon changes'
printf 'incompatible-upstream\n' > "$FIXTURE/seed/wings/router.txt"
tar -czf "$FIXTURE/archives/wings.tgz" -C "$FIXTURE/seed" wings
must_fail
"$FIXTURE/usr/local/bin/wings" version | grep -q 1.2.4
grep -q 'routing contract' "$FIXTURE/output"
echo 'PASS: incompatible upstream routing preserves the installed daemon'
test "$(cat "$FIXTURE/etc/pelican/config.yml")" = preserve-native-config
test "$(sha256sum "$FIXTURE/etc/pelican/ibyte-restic.json")" = "$profile_hash"
echo 'Latest-source installer fixtures passed: 8 cases; fake downloads/compiler/systemd only.'
