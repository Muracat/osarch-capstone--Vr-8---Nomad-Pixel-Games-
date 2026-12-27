#Nomad Pixel Games - Windows Onboarding
$ErrorActionPreference = "Stop"
$CsvPath = Join-Path $PSScriptRoot "..\data\employees.csv"
$HomeRoot = "C:\Company\Users"
if (-not (Test-Path $CsvPath)) {
throw "Employees CSV file not found: $CsvPath"
}
New-Item -Path $HomeRoot -ItemType Directory -Force | Out-Null
$Employees = Import-Csv -Path $CsvPath
foreach ($Employee in $Employees) {
$Username = $Employee.username
$GroupName = $Employee.groups
if (-not (Get-LocalGroup -Name $GroupName -ErrorAction SilentlyContinue)) {
    New-LocalGroup -Name $GroupName | Out-Null
}

if (-not (Get-LocalUser -Name $Username -ErrorAction SilentlyContinue)) {
    $Password = Read-Host "Set password for $Username" -AsSecureString
    New-LocalUser -Name $Username `
        -FullName $Employee.fullname `
        -Password $Password `
        -Description ($Employee.department + " - " + $Employee.role) | Out-Null
}

$User = Get-LocalUser -Name $Username
$Members = @(Get-LocalGroupMember -Group $GroupName)
$AlreadyMember = $Members | Where-Object { $_.SID.Value -eq $User.SID.Value }

if (-not $AlreadyMember) {
    Add-LocalGroupMember -Group $GroupName -Member $Username
}

$FolderPath = Join-Path $HomeRoot $Username
New-Item -Path $FolderPath -ItemType Directory -Force | Out-Null

$Account = $env:COMPUTERNAME + "\" + $Username
& icacls $FolderPath /grant:r ($Account + ":(OI)(CI)M") | Out-Null

if ($LASTEXITCODE -ne 0) {
    throw "Failed to set folder permissions for $Username"
}

Write-Host "Ready: $Username"
}
Write-Host "Onboarding completed successfully."
