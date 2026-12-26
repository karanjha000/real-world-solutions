[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'
Write-Host "Downloading Flutter SDK..."
Invoke-WebRequest -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.27.4-stable.zip' -OutFile 'D:/flutter.zip' -UseBasicParsing
$size = (Get-Item 'D:/flutter.zip').Length
Write-Host "Downloaded: $size bytes"
if ($size -gt 100000000) {
    Write-Host "SUCCESS: Flutter SDK downloaded"
} else {
    Write-Host "WARNING: File seems too small, download may have failed"
}
