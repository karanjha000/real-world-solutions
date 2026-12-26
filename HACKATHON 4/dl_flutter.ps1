[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'
$url = 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.27.4-stable.zip'
$out = 'D:/flutter.zip'
Write-Host "Downloading Flutter..."
try {
    Invoke-WebRequest -Uri $url -OutFile $out -UseBasicParsing
    $size = (Get-Item $out -ErrorAction SilentlyContinue).Length
    Write-Host "Downloaded: $size bytes"
    if ($size -gt 100000000) { Write-Host "SUCCESS" } else { Write-Host "FAILED: file too small" }
} catch {
    Write-Host "ERROR: $_"
}
