# Abre el emulador Android (si no está abierto) y ejecuta la app con el .env.
# Uso: powershell -ExecutionPolicy Bypass -File .\run_sim.ps1
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
Set-Location $root

$avd = 'Pixel_8_Pro'
$adb = Get-Command adb -ErrorAction SilentlyContinue
if ($null -eq $adb) {
  $adbPath = Join-Path $env:ANDROID_HOME 'platform-tools\adb.exe'
  if (-not (Test-Path $adbPath)) { throw 'No se encontró adb.' }
} else {
  $adbPath = $adb.Source
}

function Get-EmulatorId {
  $line = & $adbPath devices | Where-Object { $_ -match '^emulator-\d+\s+device$' } | Select-Object -First 1
  if ($null -eq $line) { return $null }
  return ($line -split '\s+')[0]
}

$deviceId = Get-EmulatorId
if ($null -eq $deviceId) {
  Write-Host "Lanzando emulador $avd ..."
  flutter emulators --launch $avd
  & $adbPath wait-for-device
  Start-Sleep -Seconds 3
  $deviceId = Get-EmulatorId
}

if ($null -eq $deviceId) { throw 'El emulador no aparece en adb devices.' }

Write-Host "Ejecutando en $deviceId ..."
flutter run -d $deviceId --dart-define-from-file=.env
