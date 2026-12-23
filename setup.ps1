# Installs or updates the usage collector on Windows. Safe to run again. release.ts fills in the version and checksum.
# Works in Windows PowerShell 5.1. It never calls exit, which would close the window it was pasted into.
& {
  $ErrorActionPreference = 'Stop'
  $ProgressPreference = 'SilentlyContinue' # the progress bar makes downloads many times slower in PowerShell 5.1
  $from = if ($env:USAGE_TELEMETRY_DOWNLOAD) { $env:USAGE_TELEMETRY_DOWNLOAD } else { 'https://github.com/Priyajit-tech/ai-usage-dashboard/releases/download/v0.5.0' }
  $userHome = if ($env:USAGE_TELEMETRY_HOME) { $env:USAGE_TELEMETRY_HOME } else { $env:USERPROFILE }
  $base = Join-Path $userHome '.usage-telemetry'
  $work = Join-Path ([IO.Path]::GetTempPath()) ('usage-setup-' + [guid]::NewGuid().ToString('N'))
  function Say($text) { Write-Host ''; Write-Host "==> $text" }
  try {
    New-Item -ItemType Directory -Path $work | Out-Null
    $zip = Join-Path $work 'program.zip'
    Say 'Downloading version 0.5.0. This can take a minute.'
    try {
      [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
      Invoke-WebRequest -UseBasicParsing -Uri "$from/usage-collector-windows.zip" -OutFile $zip
    } catch { throw "The program could not be downloaded: $($_.Exception.Message) Check your internet connection and try again. Nothing was changed." }
    if ((Get-FileHash -Algorithm SHA256 $zip).Hash -ne '065aa00fe534af6e3ec938718c79248d5c9dbb83b0765036a106e60bb8245abe') { throw 'The download is damaged or not the expected file. Try again. If it happens twice, tell your admin. Nothing was changed.' }
    Expand-Archive -Path $zip -DestinationPath $work
    $program = Join-Path $work 'usage-collector.exe'
    if (-not (Test-Path $program)) { throw 'The program is missing after unpacking. Your antivirus may have blocked it. Tell your admin. Nothing was changed.' }
    $options = @('install')
    if (Test-Path (Join-Path $base 'config.json')) { $options += '--keep'; Say 'Updating. Your settings stay.' } else { Say 'Installing' }
    # Not piped, so that it can ask for the install code.
    & $program $options
    if ($LASTEXITCODE -ne 0) { throw 'See the message above.' }
    Say 'Done. This is its status:'
    & (Join-Path $base 'usage-collector.exe') status
  } catch {
    Write-Host ''; Write-Host "Stopped: $($_.Exception.Message)" -ForegroundColor Red
  } finally {
    if (Test-Path $work) { Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue }
  }
}
