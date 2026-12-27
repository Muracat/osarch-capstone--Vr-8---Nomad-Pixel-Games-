# Writes this PC's hardware row to the company share.
# Safe to run again: the file is replaced, not appended.
# Usage: .\scripts\PowerShell\inventory-windows.ps1   (connect to the share first)
param([string]$Share = '\\10.20.30.10\assets\shared')
$ErrorActionPreference = 'Stop'

$os     = Get-CimInstance Win32_OperatingSystem
$pc     = Get-CimInstance Win32_ComputerSystem
$cpu    = Get-CimInstance Win32_Processor | Select-Object -First 1
$disks  = Get-CimInstance Win32_DiskDrive | Measure-Object -Property Size -Sum
$system = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

$row = [PSCustomObject]@{
    hostname     = $env:COMPUTERNAME
    os           = $os.Caption.Trim()
    cpu          = $cpu.Name.Trim()
    cpu_threads  = $pc.NumberOfLogicalProcessors
    ram_gb       = [math]::Round($pc.TotalPhysicalMemory / 1GB)
    disk_gb      = [math]::Round($disks.Sum / 1GB)
    disk_free_gb = [math]::Round($system.FreeSpace / 1GB)
    collected_on = Get-Date -Format 'yyyy-MM-dd'
}

$file = Join-Path $Share "inventory-$env:COMPUTERNAME.csv"
$row | Export-Csv -Path $file -NoTypeInformation -Encoding ASCII
Write-Host "Saved: $file"
Get-Content $file
