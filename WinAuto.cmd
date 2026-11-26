@echo off
rem =====================================================================
rem  WinAuto launcher
rem  Chỉ cần double-click file này. Tool sẽ tự xin quyền Admin.
rem =====================================================================
setlocal
set "HERE=%~dp0"
if exist "%HERE%src\WinAuto.ps1" (
    set "TARGET=%HERE%src\WinAuto.ps1"
) else (
    set "TARGET=%HERE%WinAuto.ps1"
)
if not exist "%TARGET%" (
    echo Khong tim thay WinAuto.ps1
    pause
    exit /b 1
)
start "" /b powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%TARGET%"
exit /b 0
