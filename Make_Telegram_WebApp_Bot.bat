@echo off
chcp 65001 > nul
title Xikosik Clipp Studio — Telegram WebApp Bot Generator
cd /d "%~dp0"
set PYTHONUTF8=1
python -c "import requests" 2>nul || python -m pip install requests flask
python tg_webapp_launcher.py
pause
