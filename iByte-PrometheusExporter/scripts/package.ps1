$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
& php (Join-Path $repo 'scripts/package-plugin.php') 'iByte-PrometheusExporter'
if ($LASTEXITCODE) { exit $LASTEXITCODE }
