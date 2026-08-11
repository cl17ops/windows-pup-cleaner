# Remove Chinese PUP Cleanup Script
# Targets: 360 SafeGuard, LuDaShi, WinClean, ProZip, AnyWhere and similar bundleware
# Usage: Run as Administrator in Safe Mode for maximum effectiveness
param([switch]$SafeMode)

$ErrorActionPreference = "Continue"

$TARGETS = @(
    @{Name="360 SafeGuard";     Path="C:\Program Files (x86)\360";       DrvPrefix="360"},
    @{Name="LuDaShi";           Path="C:\Program Files (x86)\LuDaShi";   DrvPrefix="ComputerZ"},
    @{Name="WinClean";          Path="C:\Program Files (x86)\WinClean";  DrvPrefix="WCL"},
    @{Name="ProZip";            Path="C:\Program Files (x86)\ProZip";    DrvPrefix="ProZip"},
    @{Name="AnyWhere";          Path="C:\Program Files (x86)\AnyWhere";  DrvPrefix="AnyWhere"}
)

$EXTRA_DIRS = @(
    "C:\360SANDBOX","C:\Sandbox\lenovo","C:\Sandbox\_DEL_lenovo",
    "C:\ProgramData\360Safe","C:\ProgramData\360SD","C:\ProgramData\360",
    "F:\360Downloads"
)

$EXTRA_APPDATA = @(
    "$env:APPDATA\360Safe","$env:LOCALAPPDATA\360","$env:LOCALAPPDATA\360Safe",
    "$env:LOCALAPPDATA\ComputerZ","$env:LOCALAPPDATA\LuDaShi",
    "$env:LOCALAPPDATA\WinClean","$env:LOCALAPPDATA\ProZip"
)

$DRV_SEARCH_KEYS = @("360","ComputerZ","LuDaShi","WinClean","ProZip","AnyWhere")
$REG_UNINSTALL_PATTERN = "360|LuDaShi|鲁大师|WinClean|Windows清理优化|ProZip|PRO解压|AnyWhere"
$REG_STARTUP_PATTERN = "360|LuDaShi|鲁大师|ComputerZ|WinClean|ProZip|AnyWhere"

function Kill-All {
    Write-Host "[KILL] Processes..." -F Yellow
    Get-Process -Name "360*","ZhuDongFangYu*","ComputerZ*","LuDaShi*","Ludashi*","WinClean*","ProZip*","AnyWhere*" -EA 0 | Stop-Process -Force -EA 0
    taskkill /f /im ZhuDongFangYu.exe 2>$null
    taskkill /f /im 360Tray.exe 2>$null
    taskkill /f /im 360tray.exe 2>$null
    taskkill /f /im ComputerZ*.exe 2>$null
    Start-Sleep 2
    Write-Host "  Done" -F Green
}

function Stop-SvcsAndDrivers {
    Write-Host "[SVC] Services and drivers..." -F Yellow
    # Collect all known service/driver names from registry
    $allSvcNames = @()
    foreach ($kw in $DRV_SEARCH_KEYS) {
        $found = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services" -EA 0 | Where-Object { $_.PSChildName -match $kw }
        $found | ForEach-Object { $allSvcNames += $_.PSChildName }
    }
    $allSvcNames = $allSvcNames | Sort-Object -Unique

    foreach ($name in $allSvcNames) {
        sc.exe stop $name 2>$null
        sc.exe config $name start=disabled 2>$null
        sc.exe delete $name 2>$null
    }
    fltmc unload 360Box64 2>$null
    fltmc unload 360FsFlt 2>$null
    Write-Host "  Done" -F Green
}

function Remove-Files {
    Write-Host "[FILE] Deleting..." -F Yellow
    $deleted = 0; $locked = 0

    # Main targets
    foreach ($t in $TARGETS) {
        if (Test-Path $t.Path) {
            try { Remove-Item $t.Path -Recurse -Force -EA Stop; $deleted++ }
            catch { Rename-Item $t.Path -NewName "$($t.Path)_DEL" -Force -EA 0; $locked++ }
        }
    }

    # Extra directories
    foreach ($d in $EXTRA_DIRS) {
        if (Test-Path $d) {
            try { Remove-Item $d -Recurse -Force -EA Stop } catch {}
        }
    }

    # AppData
    foreach ($d in $EXTRA_APPDATA) {
        if (Test-Path $d) {
            Remove-Item $d -Recurse -Force -EA 0
        }
    }

    # Driver .sys files
    $drvDirs = @("C:\WINDOWS\system32\DRIVERS","C:\WINDOWS\system32\Drivers")
    foreach ($dir in $drvDirs) {
        foreach ($kw in $DRV_SEARCH_KEYS) {
            Get-ChildItem $dir -Filter "$kw*" -EA 0 | ForEach-Object {
                try { Remove-Item $_.FullName -Force -EA Stop }
                catch { Rename-Item $_.FullName -NewName "$($_.Name).dead" -Force -EA 0 }
            }
        }
    }

    Write-Host "  Deleted:$deleted Locked:$locked" -F Green
}

function Clean-Registry {
    Write-Host "[REG] Cleaning..." -F Yellow

    # Software keys
    $regKeys = @(
        "HKLM:\SOFTWARE\WOW6432Node\360Safe","HKLM:\SOFTWARE\360Safe",
        "HKCU:\SOFTWARE\360Safe","HKLM:\SOFTWARE\WOW6432Node\360",
        "HKLM:\SOFTWARE\WOW6432Node\LuDaShi"
    )
    foreach ($k in $regKeys) { Remove-Item $k -Recurse -Force -EA 0 }

    # Uninstall entries
    $uninstBases = @(
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall",
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"
    )
    foreach ($base in $uninstBases) {
        Get-ChildItem $base -EA 0 | ForEach-Object {
            $p = Get-ItemProperty $_.PSPath -EA 0
            if ($p.DisplayName -match $REG_UNINSTALL_PATTERN) {
                Remove-Item $_.PSPath -Recurse -Force -EA 0
            }
        }
    }

    # Startup entries
    $runKeys = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
    )
    foreach ($key in $runKeys) {
        $props = Get-ItemProperty $key -EA 0
        if ($props) {
            $props.PSObject.Properties | Where-Object { $_.Value -match $REG_STARTUP_PATTERN } | ForEach-Object {
                Remove-ItemProperty -Path $key -Name $_.Name -Force -EA 0
            }
        }
    }

    # Driver service entries (deep clean)
    foreach ($kw in $DRV_SEARCH_KEYS) {
        Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services" -EA 0 | Where-Object { $_.PSChildName -match $kw } | ForEach-Object {
            Remove-Item $_.PSPath -Recurse -Force -EA 0
        }
    }

    # PendingFileRenameOperations for locked items
    $pending = @()
    $existing = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager" -Name "PendingFileRenameOperations" -EA 0).PendingFileRenameOperations
    if ($existing) { $pending += $existing }
    foreach ($t in $TARGETS) {
        if (Test-Path $t.Path) { $pending += "\??\$($t.Path)"; $pending += "" }
    }
    foreach ($d in $EXTRA_DIRS) {
        if (Test-Path $d) { $pending += "\??\$d"; $pending += "" }
    }
    if ($pending.Count -gt 0) {
        $pending += ""
        try {
            New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager" -Name "PendingFileRenameOperations" -Value $pending.ToArray() -PropertyType MultiString -Force | Out-Null
        } catch {}
    }

    Write-Host "  Done" -F Green
}

# ── MAIN ──
Write-Host ""
Write-Host "══════════════════════════════" -F Cyan
Write-Host "  CHINESE PUP CLEANUP TOOL" -F Cyan
Write-Host "══════════════════════════════" -F Cyan
Write-Host ""

Kill-All
Stop-SvcsAndDrivers
Remove-Files
Clean-Registry

Write-Host ""
Write-Host "══════════════════════════════" -F Cyan
Write-Host "  COMPLETE" -F Green
Write-Host "══════════════════════════════" -F Cyan
