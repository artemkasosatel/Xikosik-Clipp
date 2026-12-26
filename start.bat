@echo off
setlocal DisableDelayedExpansion
chcp 65001 >nul
cd /d "%~dp0" || exit /b 1
set "PYTHONUTF8=1"
if exist "%~dp0.venv\Scripts\python.exe" set "PATH=%~dp0.venv\Scripts;%PATH%"
set "XIKOSIK_COMMERCIAL=1"
call "1_Install_Libs.bat" --ensure
if errorlevel 1 exit /b 1
python subtitles_plugin.py
set "status=%errorlevel%"
pause
exit /b %status%
