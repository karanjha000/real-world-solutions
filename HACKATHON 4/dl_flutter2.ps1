[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'
$out = 'D:/flutter_sdk.zip'
if (Test-Path $out) { Remove-Item $out -Force }
Write-Host "Downloading Flutter SDK..."
try {
    Invoke-WebRequest -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.27.4-stable.zip' -OutFile $out -UseBasicParsing
    $size = (Get-Item $out).Length
    Write-Host "Downloaded: $size bytes"
    if ($size -gt 100000000) { Write-Host "SUCCESS" } else { Write-Host "FAILED: file too small = $size" }
} catch {
    Write-Host "ERROR: $_"
}
