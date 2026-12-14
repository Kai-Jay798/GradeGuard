@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -File "%~dp0Start-GradeGuard.ps1" -StopLocal
if errorlevel 1 pause
