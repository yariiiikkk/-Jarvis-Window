@echo off
cd /d "%~dp0"
venv\Scripts\python.exe -m pip install scipy num2words
venv\Scripts\python.exe get_silero.py
pause
