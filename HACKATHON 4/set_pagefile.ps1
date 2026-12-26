# Increase Windows paging file to fix Dart VM memory errors
# Requires restart to take effect
$computerSystem = Get-WmiObject Win32_ComputerSystem -EnableAllPrivileges
$computerSystem.AutomaticManagedPagefile = $false
$pagefile = Get-WmiObject Win32_PageFileSetting -Filter "Name='C:\\pagefile.sys'" -ErrorAction SilentlyContinue
if (-not $pagefile) {
    Set-WmiInstance -Class Win32_PageFileSetting -Arguments @{Name="C:\pagefile.sys"; InitialSize=16384; MaximumSize=32768} -ErrorAction SilentlyContinue | Out-Null
    Write-Host "Created C:\pagefile.sys: 16GB initial, 32GB max"
} else {
    $pagefile.InitialSize = 16384
    $pagefile.MaximumSize = 32768
    $pagefile.Put() | Out-Null
    Write-Host "Updated C:\pagefile.sys: 16GB initial, 32GB max"
}
Write-Host "Restart required for changes to take effect."
