@echo off
cd /d "%~dp0" || exit /b 1
call "Xikosik_Install_And_Run.bat"
exit /b %errorlevel%
