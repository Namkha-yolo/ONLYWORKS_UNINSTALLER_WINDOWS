@echo off
:: OnlyWorks Uninstaller Launcher
:: This batch file launches the PowerShell uninstall script with the necessary permissions
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0UninstallOnlyWorks.ps1"
