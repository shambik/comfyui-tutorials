@echo off
rem One-click installer for the voice workflows: node packs, Python packages, models (~43.6 GB) and inputs.
rem It shows the full list and asks Y/N before downloading anything. Usage: double-click, or install.bat "D:\ComfyUI"
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
set "CODE=%ERRORLEVEL%"
echo.
pause
exit /b %CODE%
