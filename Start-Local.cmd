@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -File "%~dp0Start-GradeGuard.ps1" -Local
if errorlevel 1 pause
