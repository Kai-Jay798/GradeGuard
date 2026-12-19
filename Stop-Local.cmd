@echo off
setlocal
rem Let Windows PowerShell rebuild its own module path when launched from PowerShell 7.
set "PSModulePath="
cd /d "%~dp0"
powershell.exe -NoProfile -File "%~dp0Start-GradeGuard.ps1" -StopLocal
if errorlevel 1 pause
