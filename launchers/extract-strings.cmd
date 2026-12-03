@echo off
chcp 65001 >nul
set "S=%~dp0scripts"
if not exist "%S%\extract-strings.ps1" set "S=%~dp0..\scripts"
powershell -NoProfile -ExecutionPolicy Bypass -File "%S%\extract-strings.ps1" %*
