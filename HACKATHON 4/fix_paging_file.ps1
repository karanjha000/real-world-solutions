# Increase Windows virtual memory to fix Dart VM memory errors
# The error "VirtualAlloc failed 1455" and "Out of memory" occur when the paging file is too small.
# Flutter/Dart builds need large contiguous virtual memory even with low physical RAM.

# Create or update C:\pagefile.sys to 16384 MB initial / 32768 MB maximum
$computerSystem = Get-WmiObject Win32_ComputerSystem -EnableAllPrivileges
$computerSystem.AutomaticManagedPagefile = $false

$pagefile = Get-WmiObject Win32_PageFileSetting -Filter "Name='C:\\pagefile.sys'" -ErrorAction SilentlyContinue

if (-not $pagefile) {
    Set-WmiInstance -Class Win32_PageFileSetting -Arguments @{
        Name = 'C:\pagefile.sys'
        InitialSize = 16384
        MaximumSize = 32768
    } | Out-Null
    Write-Host 'Created pagefile: 16GB initial, 32GB max'
} else {
    $pagefile.InitialSize = 16384
    $pagefile.MaximumSize = 32768
    $pagefile.Put() | Out-Null
    Write-Host 'Updated pagefile: 16GB initial, 32GB max'
}

Write-Host 'Restart the computer for changes to take effect, then run: flutter build apk'
