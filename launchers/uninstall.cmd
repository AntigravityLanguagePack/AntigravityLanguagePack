@echo off
chcp 65001 >nul
set "S=%~dp0scripts"
if not exist "%S%\uninstall.ps1" set "S=%~dp0..\scripts"
powershell -NoProfile -ExecutionPolicy Bypass -File "%S%\uninstall.ps1" %*
