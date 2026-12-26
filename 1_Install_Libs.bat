@echo off
setlocal DisableDelayedExpansion
chcp 65001 >nul
cd /d "%~dp0" || exit /b 1
set "PYTHONUTF8=1"
echo Xikosik Clipp Studio 3.1 / Windows x64
if exist ".venv\Scripts\python.exe" goto localpy
if /i "%~1"=="--check" goto checkpy
if /i "%~1"=="--gpu-check" goto checkpy
py -3.12 -I -c "import struct;assert struct.calcsize('P')==8" >nul 2>&1
if not errorlevel 1 (
 py -3.12 -m venv .venv
 if errorlevel 1 goto failed
 goto localpy
)
python -I -c "import sys,struct;assert sys.version_info[:2]==(3,12) and struct.calcsize('P')==8" >nul 2>&1
if not errorlevel 1 (
 python -m venv .venv
 if errorlevel 1 goto failed
 goto localpy
)
if /i not "%~1"=="--launch" goto checkpy
echo Для запуска требуется Python 3.12 x64. Установить его через Windows Package Manager?
choice /C YN /M "Y - установить, N - отменить"
if errorlevel 2 goto failed
winget install --id Python.Python.3.12 --exact --source winget --scope user --architecture x64
if errorlevel 1 goto failed
"%LocalAppData%\Programs\Python\Python312\python.exe" -m venv .venv
if errorlevel 1 goto failed
:localpy
set "PATH=%~dp0.venv\Scripts;%PATH%"
:checkpy
python -I -c "import sys,struct;print(sys.version);sys.exit(0 if sys.implementation.name=='cpython' and sys.version_info[:2]==(3,12) and struct.calcsize('P')==8 else 1)"
if errorlevel 1 (
 echo Установите CPython 3.12 x64 с python.org и запустите установку заново.
 goto failed
)
call :diagnose
if not errorlevel 1 goto ready
if /i "%~1"=="--check" goto failed
if /i "%~1"=="--gpu-check" exit /b 1
echo Установка зависимостей из requirements.txt...
python -m pip install --disable-pip-version-check -r requirements.txt
if errorlevel 1 goto failed
call :diagnose
if errorlevel 1 goto failed
:ready
echo [OK] Python, библиотеки и FFmpeg готовы.
if /i "%~1"=="--check" exit /b 0
if /i "%~1"=="--ensure" exit /b 0
if /i "%~1"=="--gpu" goto gpu
if /i "%~1"=="--gpu-check" goto gpucheck
echo Для ускорения NVIDIA запустите 1_Install_Libs.bat --gpu
goto shortcut
:gpucheck
python -B -c "import ai_engine;raise SystemExit(ai_engine.setup_nvidia(False))"
exit /b %errorlevel%
:gpu
python -B -c "import ai_engine;raise SystemExit(ai_engine.setup_nvidia(True))"
exit /b %errorlevel%
:shortcut
set "APP_EXE=%~dp0Xikosik Clipp Studio.exe"
if not exist "%APP_EXE%" goto failed
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $ws=New-Object -ComObject WScript.Shell; $sc=$ws.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Xikosik Clipp Studio.lnk')); $sc.TargetPath=$env:APP_EXE; $sc.WorkingDirectory=Split-Path -LiteralPath $env:APP_EXE; $sc.Save()"
if errorlevel 1 goto failed
echo Ярлык создан на рабочем столе.
if "%~1"=="" pause
exit /b 0
:failed
echo Ошибка проверки или установки. Подробности выше.
if /i not "%~1"=="--check" pause
exit /b 1
:diagnose
python -B -c "import importlib.util as u,sys; missing=[m for m in 'flask requests numpy PIL imageio_ffmpeg cv2 faster_whisper yt_dlp yt_dlp_ejs edge_tts playwright webview openpyxl fpdf rembg cryptography onnxruntime streamlink psutil'.split() if not u.find_spec(m)]; sys.exit('Missing: '+', '.join(missing) if missing else 0)"
if errorlevel 1 exit /b 1
python -B -c "import inspect,psutil,flask,requests,numpy,PIL.Image,imageio_ffmpeg,cv2,webview,cryptography,onnxruntime,subprocess; assert 'storage_path' in inspect.signature(webview.start).parameters and 'text_select' in inspect.signature(webview.create_window).parameters, 'Update pywebview';subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),'-version'],stdout=subprocess.DEVNULL,check=True)"
exit /b %errorlevel%
