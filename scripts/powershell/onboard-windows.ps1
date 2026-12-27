# Nomad Pixel Games - Windows employee onboarding
# Run PowerShell as Administrator:
#   .\scripts\PowerShell\onboard-windows.ps1
# Optional CSV path:
#   .\scripts\PowerShell\onboard-windows.ps1 -CsvPath .\data\employees.csv

[CmdletBinding()]
param(
    [string]$CsvPath = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) "data\employees.csv"),
    [string]$HomeRoot = "C:\Company\Users"
)

$ErrorActionPreference = "Stop"

# Local account/group cmdlets require an elevated PowerShell session.
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Open PowerShell as Administrator and run this script again."
}

if (-not (Test-Path -LiteralPath $CsvPath -PathType Leaf)) {
    throw "Employees CSV file not found: $CsvPath"
}

$employees = Import-Csv -LiteralPath $CsvPath
if (-not $employees -or
    -not ($employees[0].PSObject.Properties.Name -contains "username") -or
    -not ($employees[0].PSObject.Properties.Name -contains "groups")) {
    throw "CSV must contain username, fullname, department, role, groups columns."
}

New-Item -Path $HomeRoot -ItemType Directory -Force | Out-Null

# Ask once, not once per employee. This password is applied only to accounts
# that do not already exist. Use a temporary password suitable for your lab.
$needsNewUsers = @(
    $employees | Where-Object {
        -not [string]::IsNullOrWhiteSpace($_.username) -and
        -not (Get-LocalUser -Name $_.username -ErrorAction SilentlyContinue)
    }
)

$initialPassword = $null
if ($needsNewUsers.Count -gt 0) {
    $initialPassword = Read-Host "Enter one temporary password for the new local accounts" -AsSecureString
}

foreach ($employee in $employees) {
    $username = ([string]$employee.username).Trim()
    $groupName = ([string]$employee.groups).Trim()

    if ([string]::IsNullOrWhiteSpace($username) -or
        [string]::IsNullOrWhiteSpace($groupName)) {
        throw "CSV contains an empty username or group."
    }

    if ($username -notmatch '^[A-Za-z0-9_.-]+$' -or
        $groupName -notmatch '^[A-Za-z0-9_.-]+$') {
        throw "Unsafe username or group name in CSV: $username / $groupName"
    }

    Write-Host "Processing $username ($groupName)..."

    # Create group only when it does not exist.
    if (-not (Get-LocalGroup -Name $groupName -ErrorAction SilentlyContinue)) {
        New-LocalGroup -Name $groupName | Out-Null
        Write-Host "  Created group: $groupName"
    }
    else {
        Write-Host "  Group already exists: $groupName"
    }

    # Create account only when it does not exist.
    $localUser = Get-LocalUser -Name $username -ErrorAction SilentlyContinue
    if (-not $localUser) {
        $description = "$($employee.department) - $($employee.role)"
        New-LocalUser `
            -Name $username `
            -FullName ([string]$employee.fullname) `
            -Password $initialPassword `
            -Description $description | Out-Null

        $localUser = Get-LocalUser -Name $username
        Write-Host "  Created user: $username"
    }
    else {
        Write-Host "  User already exists: $username"
    }

    # Add to the required group only if not already a member.
    $members = @(Get-LocalGroupMember -Group $groupName -ErrorAction Stop)
    $alreadyMember = $members | Where-Object {
        $_.SID.Value -eq $localUser.SID.Value
    }

    if (-not $alreadyMember) {
        Add-LocalGroupMember -Group $groupName -Member $username
        Write-Host "  Added $username to $groupName"
    }
    else {
        Write-Host "  $username is already in $groupName"
    }

    # Add to the built-in Users group (by SID, works in any Windows language)
    # so the account can sign in.
    try {
        Add-LocalGroupMember -SID "S-1-5-32-545" -Member $username
    }
    catch [Microsoft.PowerShell.Commands.MemberExistsException] {
        # Already a member: nothing to do.
    }

    # Create a private folder: remove inherited rights, then grant SYSTEM and
    # Administrators Full control and the employee Modify.
    $folderPath = Join-Path $HomeRoot $username
    New-Item -Path $folderPath -ItemType Directory -Force | Out-Null

    $accountName = "$env:COMPUTERNAME\$username"
    & icacls.exe $folderPath /inheritance:r /grant:r "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-544:(OI)(CI)F" "${accountName}:(OI)(CI)M" | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to set folder permissions for $username at $folderPath"
    }

    Write-Host "  Personal folder ready: $folderPath"
}

if ($initialPassword) {
    $initialPassword.Dispose()
}

Write-Host "Windows onboarding completed."
