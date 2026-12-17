@echo off
cd /d "%~dp0"
if not exist venv\Scripts\python.exe (
  echo venv not found - run install.bat first.
  pause
  exit /b 1
)
echo Installing torch (CPU), num2words and scipy - about 250 MB...
venv\Scripts\python.exe -m pip install torch num2words scipy
if errorlevel 1 (echo pip failed & pause & exit /b 1)
venv\Scripts\python.exe get_silero.py
if errorlevel 1 (
  echo.
  echo Silero model was NOT installed - see messages above.
  pause
  exit /b 1
)
echo.
echo Done. Restart Jarvis and pick a Silero voice in the list.
pause
