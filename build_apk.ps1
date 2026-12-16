# Genera el APK Release con las credenciales del .env incrustadas.
# Uso: powershell -ExecutionPolicy Bypass -File .\build_apk.ps1
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
Set-Location $root

$envFile = Join-Path $root '.env'
if (-not (Test-Path $envFile)) {
  throw 'No existe .env. Copia .env.example a .env y rellena las credenciales.'
}

$lines = Get-Content $envFile
$url = ($lines | Where-Object { $_ -like 'SUPABASE_URL=*' } | Select-Object -First 1).Split('=', 2)[1]
$key = ($lines | Where-Object { $_ -like 'SUPABASE_PUBLISHABLE_KEY=*' } | Select-Object -First 1).Split('=', 2)[1]
if ([string]::IsNullOrWhiteSpace($key)) {
  $key = ($lines | Where-Object { $_ -like 'SUPABASE_ANON_KEY=*' } | Select-Object -First 1).Split('=', 2)[1]
}
if ([string]::IsNullOrWhiteSpace($url) -or [string]::IsNullOrWhiteSpace($key)) {
  throw 'Faltan SUPABASE_URL o la key en .env (no se muestra la key por seguridad).'
}

flutter build apk --release --dart-define-from-file=.env
if ($LASTEXITCODE -ne 0) { throw "flutter build apk falló con código $LASTEXITCODE" }

$apk = Join-Path $root 'build\app\outputs\flutter-apk\app-release.apk'
if (-not (Test-Path $apk)) { throw 'No se encontró el APK generado.' }
Write-Host "APK listo: $apk"
