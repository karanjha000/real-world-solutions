[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'
Write-Host "Downloading PostgreSQL 17..."
Invoke-WebRequest -Uri 'https://get.enterprisedb.com/postgresql-17-installers/postgresql-17.4-1-windows-x64.exe' -OutFile 'D:/postgresql-17-installer.exe' -UseBasicParsing
$size = (Get-Item 'D:/postgresql-17-installer.exe').Length
Write-Host "Downloaded: $size bytes"
if ($size -gt 50000000) {
    Write-Host "SUCCESS: PostgreSQL installer downloaded"
} else {
    Write-Host "WARNING: File seems too small"
}
