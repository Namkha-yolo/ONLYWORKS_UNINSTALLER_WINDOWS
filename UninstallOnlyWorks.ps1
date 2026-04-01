# OnlyWorks Uninstaller for Windows
# This script completely removes OnlyWorks Desktop, all its data, and then removes itself

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName Microsoft.VisualBasic

# Get the directory this script is running from (for self-deletion)
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# Show confirmation dialog
$confirm = [System.Windows.Forms.MessageBox]::Show(
    "This will completely remove OnlyWorks Desktop and all its data from your PC.`n`nThis action cannot be undone.",
    "Uninstall OnlyWorks",
    [System.Windows.Forms.MessageBoxButtons]::OKCancel,
    [System.Windows.Forms.MessageBoxIcon]::Warning
)

if ($confirm -ne [System.Windows.Forms.DialogResult]::OK) {
    exit 0
}

# Quit OnlyWorks if running
$processes = Get-Process -Name "OnlyWorks Desktop", "OnlyWorks*" -ErrorAction SilentlyContinue
if ($processes) {
    $processes | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
}

# Remove application from common install locations
$installPaths = @(
    "$env:LOCALAPPDATA\Programs\OnlyWorks Desktop",
    "$env:LOCALAPPDATA\Programs\onlyworks-desktop",
    "$env:ProgramFiles\OnlyWorks Desktop",
    "${env:ProgramFiles(x86)}\OnlyWorks Desktop"
)

foreach ($path in $installPaths) {
    if (Test-Path $path) {
        Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Remove app data
$appDataPaths = @(
    "$env:APPDATA\OnlyWorks Desktop",
    "$env:APPDATA\screenshot-app",
    "$env:APPDATA\onlyworks-desktop",
    "$env:LOCALAPPDATA\OnlyWorks Desktop",
    "$env:LOCALAPPDATA\onlyworks-desktop"
)

foreach ($path in $appDataPaths) {
    if (Test-Path $path) {
        Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Remove Electron/Chromium cache and crash data
$cachePaths = @(
    "$env:LOCALAPPDATA\OnlyWorks Desktop\Cache",
    "$env:LOCALAPPDATA\onlyworks-desktop\Cache",
    "$env:TEMP\OnlyWorks Desktop",
    "$env:TEMP\onlyworks-desktop"
)

foreach ($path in $cachePaths) {
    if (Test-Path $path) {
        Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Remove desktop and Start Menu shortcuts
$shortcutPaths = @(
    "$env:USERPROFILE\Desktop\OnlyWorks Desktop.lnk",
    "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\OnlyWorks Desktop.lnk",
    "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\OnlyWorks Desktop",
    "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\OnlyWorks Desktop.lnk",
    "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\OnlyWorks Desktop"
)

foreach ($path in $shortcutPaths) {
    if (Test-Path $path) {
        Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Remove registry entries (current user)
$regPaths = @(
    "HKCU:\Software\OnlyWorks Desktop",
    "HKCU:\Software\onlyworks-desktop",
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\OnlyWorks Desktop",
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\onlyworks-desktop"
)

foreach ($path in $regPaths) {
    if (Test-Path $path) {
        Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Show success dialog
[System.Windows.Forms.MessageBox]::Show(
    "OnlyWorks Desktop has been completely removed from your PC.`n`nThis uninstaller will now close and delete itself.",
    "Uninstall Complete",
    [System.Windows.Forms.MessageBoxButtons]::OK,
    [System.Windows.Forms.MessageBoxIcon]::Information
) | Out-Null

# Self-destruct: spawn background process to delete uninstaller after this script exits
$selfDestruct = @"
Start-Sleep -Seconds 3
Remove-Item -Path '$ScriptDir' -Recurse -Force -ErrorAction SilentlyContinue
"@

Start-Process powershell -ArgumentList "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command", $selfDestruct -WindowStyle Hidden

exit 0
