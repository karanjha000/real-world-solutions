[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'
$out = 'D:/flutter_sdk_' + [Guid]::NewGuid().ToString('N').Substring(0,8) + '.zip'
Write-Host "Downloading to: $out"
try {
    Invoke-WebRequest -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.27.4-stable.zip' -OutFile $out -UseBasicParsing
    $size = (Get-Item $out).Length
    Write-Host "Downloaded: $size bytes"
    if ($size -gt 100000000) {
        Write-Host "SUCCESS"
        Write-Host "FLUTTER_PATH=$out"
    } else {
        Write-Host "FAILED: file too small = $size"
    }
} catch {
    Write-Host "ERROR: $_"
}
