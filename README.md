# LDPlayer Hyper-V Fix Tool

A simple tool to fix the **"Please disable Hyper-V"** error in LDPlayer and other Android emulators on Windows 10/11.

![Windows](https://img.shields.io/badge/Windows-10%2F11-blue)
![License](https://img.shields.io/badge/License-MIT-green)

## The Problem

When you try to run LDPlayer (or BlueStacks, NoxPlayer, MEmu, etc.), you may see this error:

> **"Please disable Hyper-V in Windows features and restart your computer"**

This happens even after you've already disabled Hyper-V! That's because other Windows features also use the hypervisor:

| Feature | Why It Causes Issues |
|---------|---------------------|
| **Memory Integrity** | Uses virtualization to protect Windows |
| **Virtual Machine Platform** | Required by WSL2 and Windows Sandbox |
| **Windows Hypervisor Platform** | Allows third-party virtualization tools |
| **Windows Sandbox** | Uses Hyper-V technology |
| **WSL (Windows Subsystem for Linux)** | WSL2 uses the hypervisor |

## The Solution

This tool disables ALL of these features automatically.

## How to Use

### Easy Method (Recommended)

1. **Download** `Fix-LDPlayer.bat`
2. **Double-click** the file
3. **Click "Yes"** when Windows asks for permission
4. **Press any key** to start
5. **Press Y** to restart when done

That's it! After restart, LDPlayer will work.

### PowerShell Method (Advanced)

For advanced users who want more control:

```powershell
# Check status only (doesn't change anything)
.\Fix-LDPlayer-HyperV.ps1 -CheckOnly

# Apply fixes
.\Fix-LDPlayer-HyperV.ps1

# Force apply even if no issues detected
.\Fix-LDPlayer-HyperV.ps1 -Force
```

## What This Tool Does

| Step | Action | Why |
|------|--------|-----|
| 1 | Disables Hyper-V | Main cause of the error |
| 2 | Disables Virtual Machine Platform | Used by WSL2/Sandbox |
| 3 | Disables Windows Sandbox | Uses Hyper-V technology |
| 4 | Disables WSL | WSL2 requires hypervisor |
| 5 | Sets `hypervisorlaunchtype off` | Prevents hypervisor from loading at boot |
| 6 | Disables Memory Integrity | **Most common hidden cause!** |
| 7 | Disables VBS | Virtualization Based Security |

## Compatibility

Works with:
- LDPlayer
- BlueStacks
- NoxPlayer
- MEmu
- Genymotion
- Android Studio Emulator (with Intel HAXM)
- Any emulator that requires hardware virtualization

## Reversing Changes

If you need to re-enable these features (for Docker, WSL2, etc.):

### Re-enable via Windows Settings:
1. Open **Windows Security**
2. Go to **Device Security** > **Core isolation details**
3. Turn ON **Memory integrity**
4. Restart

### Re-enable via PowerShell (Admin):
```powershell
# Enable Hyper-V
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All

# Enable WSL
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux

# Enable Memory Integrity
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" -Name "Enabled" -Value 1

# Set hypervisor to auto
bcdedit /set hypervisorlaunchtype auto
```

## FAQ

**Q: Is this safe?**
A: Yes. This only disables optional Windows features. Your computer will work normally.

**Q: Will this affect my security?**
A: Disabling Memory Integrity slightly reduces security, but it's required for Android emulators. Many gamers disable it for better performance anyway.

**Q: I use Docker/WSL2. Can I still use this?**
A: No. Docker and WSL2 require the hypervisor. You cannot use both Docker/WSL2 and LDPlayer at the same time.

**Q: The error still appears after running this tool!**
A: Make sure you restarted your computer. If it still doesn't work, check Windows Update - some updates can re-enable these features.

## License

MIT License - Feel free to use, modify, and share.

## Contributing

Found a bug or have a suggestion? Open an issue or pull request!
