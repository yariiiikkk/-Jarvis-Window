@echo off
cd /d "%~dp0"
if not exist venv\Scripts\python.exe (
  echo venv not found - run install.bat first.
  pause
  exit /b 1
)
echo Installing vosk...
venv\Scripts\python.exe -m pip install vosk
if errorlevel 1 (echo pip failed & pause & exit /b 1)
venv\Scripts\python.exe get_vosk.py
if errorlevel 1 (
  echo.
  echo Vosk model was NOT installed - see messages above.
  pause
  exit /b 1
)
echo.
echo Done. Restart Jarvis - it will wait for the word "Jarvis" hands-free.
pause
