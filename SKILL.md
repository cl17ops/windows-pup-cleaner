---
name: remove-chinese-pup
description: |
  Remove common Chinese PUPs: 360 SafeGuard, LuDaShi, WinClean, ProZip, AnyWhere, and similar forced-install bundleware.
  These programs use kernel-level self-protection; removal needs Safe Mode boot or admin + reboot cycle.
  Trigger when user asks to remove/uninstall 360, LuDaShi, WinClean, ProZip, AnyWhere, or any recently force-installed Chinese junk software.
agent_created: true
---

# Remove Chinese PUP (360 / LuDaShi / WinClean / ProZip)

## Core Problem

Kernel drivers protect processes, files, and registry keys. Normal tools fail with "Access Denied".

## Solution

### Automated (preferred, one command):
```
scripts/cleanup_pup.ps1   # Run as Administrator in Safe Mode
```

### If not in Safe Mode yet:
```bat
bcdedit /set {current} safeboot network
shutdown /r /t 0
```
After boot, run `scripts/cleanup_pup.ps1` as admin, then:
```
bcdedit /deletevalue safeboot
shutdown /r /t 0
```

### Without Safe Mode (partial):
Script still disables drivers/services, deletes non-locked files, and marks locked files via `PendingFileRenameOperations` for reboot cleanup.

## Targets

| Software | Main Dir | Driver Prefix | Extra Dirs |
|----------|----------|---------------|------------|
| 360 SafeGuard | `C:\Program Files (x86)\360` | `360` | `C:\360SANDBOX`, `C:\ProgramData\360Safe`, `C:\ProgramData\360SD` |
| LuDaShi | `C:\Program Files (x86)\LuDaShi` | `ComputerZ` | AppData |
| WinClean | `C:\Program Files (x86)\WinClean` | `WCL` | `%LOCALAPPDATA%\WinClean` |
| ProZip | `C:\Program Files (x86)\ProZip` | `ProZip` | - |
| AnyWhere | `C:\Program Files (x86)\AnyWhere` | `AnyWhere` | - |

Also removes: driver `.sys` files from `C:\Windows\System32\drivers\`, registry Software/Uninstall/Startup/Service keys.

## Verification Checklist

1. `Get-Process *360*` / `*ZhuDongFangYu*` / `*ComputerZ*` -- none
2. `Get-Service ZhuDongFangYu,Q360AMPPL` -- not found
3. `Get-ChildItem C:\Windows\System32\drivers\360*` -- empty
4. `Test-Path HKLM:\SOFTWARE\WOW6432Node\360Safe` -- False
5. No uninstall entries matching `360|LuDaShi|WinClean|ProZip|AnyWhere`

## Edge Cases

- `360UDiskGuard64.dll` resists deletion even in Safe Mode: rename -> move to `%TEMP%`
- Script auto-uses `takeown` + `icacls` for permission-locked files
- After cleanup always run `bcdedit /deletevalue safeboot` to exit Safe Mode
- Total execution: ~60-120 seconds in Safe Mode
