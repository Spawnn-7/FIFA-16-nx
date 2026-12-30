# Fifa 16 nx v0.1: runs the code generator on app/renut_manifest.toml (image dump to out/renut_image.bin).
# Passes the manifest by absolute path with forward slashes so fingerprints match CMake's codegen step (from brazuca-nx).
param([string]$Rexglue = "", [string]$Log = "")
$root = Split-Path -Parent $PSScriptRoot
if (-not $Rexglue) { $Rexglue = Join-Path $root "sdk\out\win-amd64\rexglue.exe" }
if (-not $Log) { $Log = Join-Path $root "out\codegen.log" }
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Log) | Out-Null
$env:REXGLUE_DUMP_IMAGE = Join-Path $root "out\renut_image.bin"
$manifest = (Join-Path $root "app\renut_manifest.toml") -replace '\\', '/'
Push-Location (Join-Path $root "app")
try {
    & $Rexglue codegen --ignore-stamp $manifest *> $Log
    $code = $LASTEXITCODE
} finally {
    Pop-Location
}
Get-Content $Log -Tail 10
exit $code
