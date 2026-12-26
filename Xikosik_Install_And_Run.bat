@echo off
setlocal DisableDelayedExpansion
chcp 65001 >nul
cd /d "%~dp0" || exit /b 1
set "PYTHONUTF8=1"
call "1_Install_Libs.bat" --launch
if errorlevel 1 exit /b 1
set "XIKOSIK_NO_AUTO_BROWSER=1"
start "" "Xikosik Clipp Studio.exe"
exit /b %errorlevel%
