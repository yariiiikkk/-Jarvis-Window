@echo off
cd /d "%~dp0"
if exist venv\Scripts\python.exe (
  venv\Scripts\python.exe -m pip install -U -r requirements.txt
) else (
  py -3.12 -m pip install -U -r requirements.txt --user
)
pause
