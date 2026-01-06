#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Fixes LDPlayer "Please disable Hyper-V" error on Windows 10/11

.DESCRIPTION
    This script disables all Windows features that can cause the hypervisor to remain active,
    preventing LDPlayer and other Android emulators from running properly.

    Features disabled:
    - Hyper-V
    - Virtual Machine Platform
    - Windows Hypervisor Platform
    - Windows Sandbox
    - Windows Subsystem for Linux (WSL)
    - Memory Integrity (Core Isolation)
    - Virtualization Based Security

.NOTES
    Author: Borin
    Requires: Administrator privileges
    A restart is required after running this script.
#>

param(
    [switch]$CheckOnly,
    [switch]$Force
)

$ErrorActionPreference = "SilentlyContinue"

function Write-Header {
    param([string]$Text)
    Write-Host ""
    Write-Host "=" * 60 -ForegroundColor Cyan
    Write-Host " $Text" -ForegroundColor Cyan
    Write-Host "=" * 60 -ForegroundColor Cyan
    Write-Host ""
}

function Write-Status {
    param(
        [string]$Name,
        [string]$Status,
        [string]$Color = "White"
    )
    Write-Host "  $Name`: " -NoNewline
    Write-Host $Status -ForegroundColor $Color
}

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click and select 'Run as Administrator'" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Header "LDPlayer Hyper-V Fix Tool"
Write-Host "This tool fixes the 'Please disable Hyper-V' error in LDPlayer"
Write-Host "and other Android emulators (BlueStacks, NoxPlayer, etc.)"
Write-Host ""

# ============================================
# CHECK CURRENT STATUS
# ============================================
Write-Header "Current System Status"

# Check Windows Features
$features = @(
    "Microsoft-Hyper-V-All",
    "Microsoft-Hyper-V",
    "Microsoft-Hyper-V-Hypervisor",
    "VirtualMachinePlatform",
    "HypervisorPlatform",
    "Microsoft-Windows-Subsystem-Linux",
    "Containers-DisposableClientVM"
)

Write-Host "Windows Features:" -ForegroundColor Yellow
$issuesFound = $false
foreach ($feature in $features) {
    $state = (Get-WindowsOptionalFeature -Online -FeatureName $feature).State
    if ($state -eq "Enabled") {
        Write-Status $feature "Enabled (PROBLEM)" "Red"
        $issuesFound = $true
    } elseif ($state -eq "Disabled") {
        Write-Status $feature "Disabled (OK)" "Green"
    } else {
        Write-Status $feature "Not Available" "Gray"
    }
}

# Check Hypervisor Launch Type
Write-Host ""
Write-Host "Boot Configuration:" -ForegroundColor Yellow
$bcdedit = bcdedit /enum | Select-String -Pattern "hypervisorlaunchtype"
if ($bcdedit -match "Off") {
    Write-Status "Hypervisor Launch Type" "Off (OK)" "Green"
} elseif ($bcdedit -match "Auto") {
    Write-Status "Hypervisor Launch Type" "Auto (PROBLEM)" "Red"
    $issuesFound = $true
} else {
    Write-Status "Hypervisor Launch Type" "Not Set (OK)" "Green"
}

# Check Memory Integrity
Write-Host ""
Write-Host "Security Features:" -ForegroundColor Yellow
$memIntegrity = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" -Name "Enabled" -ErrorAction SilentlyContinue).Enabled
if ($memIntegrity -eq 1) {
    Write-Status "Memory Integrity" "Enabled (PROBLEM)" "Red"
    $issuesFound = $true
} else {
    Write-Status "Memory Integrity" "Disabled (OK)" "Green"
}

$vbs = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard" -Name "EnableVirtualizationBasedSecurity" -ErrorAction SilentlyContinue).EnableVirtualizationBasedSecurity
if ($vbs -eq 1) {
    Write-Status "Virtualization Based Security" "Enabled (PROBLEM)" "Red"
    $issuesFound = $true
} else {
    Write-Status "Virtualization Based Security" "Disabled (OK)" "Green"
}

# If check only mode, exit here
if ($CheckOnly) {
    Write-Host ""
    if ($issuesFound) {
        Write-Host "Issues found! Run without -CheckOnly to fix." -ForegroundColor Yellow
    } else {
        Write-Host "No issues found. LDPlayer should work correctly." -ForegroundColor Green
    }
    Read-Host "Press Enter to exit"
    exit 0
}

# If no issues found, exit
if (-not $issuesFound -and -not $Force) {
    Write-Host ""
    Write-Host "No issues found! Your system should already work with LDPlayer." -ForegroundColor Green
    Write-Host "Use -Force to apply fixes anyway." -ForegroundColor Gray
    Read-Host "Press Enter to exit"
    exit 0
}

# ============================================
# APPLY FIXES
# ============================================
Write-Header "Applying Fixes"

# Disable Windows Features
Write-Host "Disabling Windows Features..." -ForegroundColor Yellow
$featuresToDisable = @(
    "Microsoft-Hyper-V-All",
    "Microsoft-Hyper-V",
    "Microsoft-Hyper-V-Hypervisor",
    "Microsoft-Hyper-V-Tools-All",
    "Microsoft-Hyper-V-Management-PowerShell",
    "Microsoft-Hyper-V-Services",
    "Microsoft-Hyper-V-Management-Clients",
    "VirtualMachinePlatform",
    "HypervisorPlatform",
    "Microsoft-Windows-Subsystem-Linux",
    "Containers-DisposableClientVM"
)

foreach ($feature in $featuresToDisable) {
    $state = (Get-WindowsOptionalFeature -Online -FeatureName $feature).State
    if ($state -eq "Enabled") {
        Write-Host "  Disabling $feature..." -NoNewline
        Disable-WindowsOptionalFeature -Online -FeatureName $feature -NoRestart -ErrorAction SilentlyContinue | Out-Null
        Write-Host " Done" -ForegroundColor Green
    }
}

# Set Hypervisor Launch Type to Off
Write-Host ""
Write-Host "Setting hypervisor launch type to Off..." -NoNewline
bcdedit /set hypervisorlaunchtype off | Out-Null
Write-Host " Done" -ForegroundColor Green

# Disable Memory Integrity
Write-Host ""
Write-Host "Disabling Memory Integrity..." -NoNewline
$regPath = "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity"
if (-not (Test-Path $regPath)) {
    New-Item -Path $regPath -Force | Out-Null
}
Set-ItemProperty -Path $regPath -Name "Enabled" -Value 0 -Type DWord
Write-Host " Done" -ForegroundColor Green

# Disable Virtualization Based Security
Write-Host "Disabling Virtualization Based Security..." -NoNewline
$regPath = "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard"
if (-not (Test-Path $regPath)) {
    New-Item -Path $regPath -Force | Out-Null
}
Set-ItemProperty -Path $regPath -Name "EnableVirtualizationBasedSecurity" -Value 0 -Type DWord
Write-Host " Done" -ForegroundColor Green

# ============================================
# COMPLETE
# ============================================
Write-Header "Fix Complete!"

Write-Host "All fixes have been applied successfully." -ForegroundColor Green
Write-Host ""
Write-Host "IMPORTANT: You must restart your computer for changes to take effect!" -ForegroundColor Yellow
Write-Host ""

$restart = Read-Host "Do you want to restart now? (Y/N)"
if ($restart -eq "Y" -or $restart -eq "y") {
    Write-Host "Restarting in 5 seconds..." -ForegroundColor Yellow
    Start-Sleep -Seconds 5
    Restart-Computer -Force
} else {
    Write-Host ""
    Write-Host "Please restart your computer manually before using LDPlayer." -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
}
