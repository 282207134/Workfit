param(
  [string]$Device = '127.0.0.1:5555'
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$adb = (Get-Command adb -ErrorAction SilentlyContinue).Source
if (-not $adb) {
  $adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
}
if (-not (Test-Path -LiteralPath $adb)) {
  throw 'Set adb on PATH or install Android platform-tools in the existing Android SDK.'
}

function Invoke-Device {
  & $adb -s $Device @args
  if ($LASTEXITCODE -ne 0) {
    throw "adb failed for device $Device ($LASTEXITCODE)."
  }
}

function Read-Override([string]$Property) {
  $description = (Invoke-Device shell wm $Property) -join "`n"
  $match = [regex]::Match($description, 'Override \w+:\s*(\S+)')
  if ($match.Success) { return $match.Groups[1].Value }
  return 'reset'
}

$oldSize = Read-Override 'size'
$oldDensity = Read-Override 'density'
Push-Location -LiteralPath $projectRoot
try {
  Invoke-Device shell wm size 750x1624
  Invoke-Device shell wm density 320
  flutter drive -d $Device --driver=test_driver/integration_test.dart --target=integration_test/workfit_test.dart
  if ($LASTEXITCODE -ne 0) { throw "Flutter integration test failed ($LASTEXITCODE)." }
} finally {
  try {
    Invoke-Device shell wm size $oldSize
  } finally {
    try { Invoke-Device shell wm density $oldDensity }
    finally { Pop-Location }
  }
}

