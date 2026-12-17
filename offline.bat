@echo off
set "OSDRIVE="
for %%d in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
    if /i not "%%d:"=="%~d0" if exist "%%d:\Windows\System32\ntoskrnl.exe" set "OSDRIVE=%%d:" & goto :menu
)
echo [ERROR] No Windows OS drive found. & pause & exit /b 1

:menu
cls
echo === OFFLINE WINRE REPAIR (OS: %OSDRIVE%) ===
echo [1] Full (CHKDSK + Offline SFC + Boot)  [2] CHKDSK /f  [3] Offline SFC  [4] bcdboot  [0] Reboot
set /p "c=Select: "
if "%c%"=="1" chkdsk %OSDRIVE% /f & sfc /scannow /offbootdir=%OSDRIVE%\ /offwindir=%OSDRIVE%\Windows & bcdboot %OSDRIVE%\Windows & pause
if "%c%"=="2" chkdsk %OSDRIVE% /f & pause
if "%c%"=="3" sfc /scannow /offbootdir=%OSDRIVE%\ /offwindir=%OSDRIVE%\Windows & pause
if "%c%"=="4" bcdboot %OSDRIVE%\Windows & pause
if "%c%"=="0" wpeutil reboot & exit /b
goto :menu