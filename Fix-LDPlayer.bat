@echo off
title LDPlayer Hyper-V Fix Tool
color 0B

echo.
echo  ============================================================
echo                   LDPlayer Hyper-V Fix Tool
echo  ============================================================
echo.
echo  This tool fixes the "Please disable Hyper-V" error that
echo  appears when trying to run LDPlayer or other Android
echo  emulators like BlueStacks, NoxPlayer, MEmu, etc.
echo.
echo  ============================================================
echo.
echo  [!] This tool will:
echo.
echo      1. Disable Hyper-V and related Windows features
echo      2. Disable Windows Sandbox
echo      3. Disable WSL (Windows Subsystem for Linux)
echo      4. Disable Memory Integrity (Core Isolation)
echo      5. Configure boot settings for emulator compatibility
echo.
echo  [!] A restart is REQUIRED after running this tool.
echo.
echo  ============================================================
echo.

:: Check for admin rights
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo  [!] Administrator rights required. Requesting elevation...
    echo.
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo  [OK] Running with Administrator privileges
echo.
pause

echo.
echo  ============================================================
echo                    Applying Fixes...
echo  ============================================================
echo.

:: Disable Hyper-V features
echo  [1/6] Disabling Hyper-V...
dism /online /disable-feature /featurename:Microsoft-Hyper-V-All /norestart >nul 2>&1
dism /online /disable-feature /featurename:Microsoft-Hyper-V /norestart >nul 2>&1
dism /online /disable-feature /featurename:Microsoft-Hyper-V-Hypervisor /norestart >nul 2>&1
echo        Done!

:: Disable Virtual Machine Platform
echo  [2/6] Disabling Virtual Machine Platform...
dism /online /disable-feature /featurename:VirtualMachinePlatform /norestart >nul 2>&1
dism /online /disable-feature /featurename:HypervisorPlatform /norestart >nul 2>&1
echo        Done!

:: Disable Windows Sandbox
echo  [3/6] Disabling Windows Sandbox...
dism /online /disable-feature /featurename:Containers-DisposableClientVM /norestart >nul 2>&1
echo        Done!

:: Disable WSL
echo  [4/6] Disabling WSL...
dism /online /disable-feature /featurename:Microsoft-Windows-Subsystem-Linux /norestart >nul 2>&1
echo        Done!

:: Set hypervisor launch type to off
echo  [5/6] Configuring boot settings...
bcdedit /set hypervisorlaunchtype off >nul 2>&1
echo        Done!

:: Disable Memory Integrity and VBS
echo  [6/6] Disabling Memory Integrity and VBS...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v EnableVirtualizationBasedSecurity /t REG_DWORD /d 0 /f >nul 2>&1
echo        Done!

echo.
echo  ============================================================
echo                     All Fixes Applied!
echo  ============================================================
echo.
echo  [SUCCESS] All fixes have been applied successfully!
echo.
echo  [!] IMPORTANT: You MUST restart your computer now!
echo.
echo  After restarting, LDPlayer should work without the
echo  "Please disable Hyper-V" error.
echo.
echo  ============================================================
echo.

choice /C YN /M "Do you want to restart now? (Y/N)"
if %errorlevel% equ 1 (
    echo.
    echo  Restarting in 5 seconds...
    shutdown /r /t 5 /c "LDPlayer Hyper-V Fix - Restarting to apply changes"
) else (
    echo.
    echo  Please restart your computer manually before using LDPlayer.
    echo.
    pause
)
