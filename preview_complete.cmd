@echo off
rem =====================================================================
rem  WinAuto - preview_complete.cmd
rem  Xem trước màn hình "HỆ THỐNG ĐÃ SẴN SÀNG" mà khách sẽ thấy sau khi cài xong.
rem  Dùng:
rem      preview_complete.cmd        -> màn hình XANH (mọi thứ OK)
rem      preview_complete.cmd err   -> màn hình ĐỎ (có lỗi, cần kỹ thuật)
rem      preview_complete.cmd auto  -> đọc log thật của máy này (nếu có)
rem  Không ảnh hưởng gì - chỉ để xem trước giao diện.
rem =====================================================================
setlocal
set "HERE=%~dp0"
set "TARGET=%HERE%payload\handover.ps1"
if not exist "%TARGET%" set "TARGET=%HERE%handover.ps1"
if not exist "%TARGET%" (
    echo Khong tim thay payload\handover.ps1
    pause
    exit /b 1
)
set "MODE=%~1"
if "%MODE%"=="" set "MODE=ok"
start "" /b powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%TARGET%" -Mode %MODE%
exit /b 0
