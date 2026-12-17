@echo off
setlocal
cd /d "%~dp0"
echo === Jarvis installer ===

set "PYEXE="
for %%C in ("py -3.13" "py -3.12" "py -3.11" "py -3.10" "python" "python3") do if not defined PYEXE call :probe %%C

if not defined PYEXE goto :nopython
:found
echo Using Python: %PYEXE%

set "PYW="
set "RUN=%PYEXE%"
if exist venv\Scripts\python.exe goto :venv_ok
if exist venv rmdir /s /q venv
echo Creating virtual environment...
"%PYEXE%" -m venv venv
if errorlevel 1 goto :venv_failed
:venv_ok
if not exist venv\Scripts\python.exe goto :venv_failed
set "RUN=%~dp0venv\Scripts\python.exe"
set "PYW=%~dp0venv\Scripts\pythonw.exe"
goto :install

:venv_failed
echo.
echo [WARN] Could not create venv. Installing into the user Python instead.
if exist venv rmdir /s /q venv
for %%D in ("%PYEXE%") do set "PYW=%%~dpDpythonw.exe"
set "RUN=%PYEXE%"
set "PIPFLAGS=--user"

:install
echo Installing dependencies...
"%RUN%" -m pip install --upgrade pip %PIPFLAGS%
"%RUN%" -m pip install -r requirements.txt %PIPFLAGS%
if errorlevel 1 goto :pipfail

echo.
echo === Self-test ===
"%RUN%" jarvis.pyw --selftest

echo.
echo Creating desktop shortcut...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make_shortcut.ps1" -Pyw "%PYW%"
echo.
echo Done. Launch Jarvis from the desktop.
pause
exit /b 0

:nopython
where winget >nul 2>nul
if errorlevel 1 goto :manual
echo.
echo Suitable Python not found. Installing Python 3.12 via winget...
winget install -e --id Python.Python.3.12 --scope user --accept-package-agreements --accept-source-agreements
call :probe "py -3.12"
if defined PYEXE goto :found
:manual
echo.
echo No suitable Python 3.10-3.13 found ^(with venv support^).
echo If winget failed, install Python 3.12 from https://www.python.org/downloads/ and tick "Add python.exe to PATH".
echo NOTE: the Microsoft Store "python" stub and Python 3.14 do not work.
pause
exit /b 1

:pipfail
echo.
echo pip install failed - see the error above.
pause
exit /b 1

:probe
%~1 -c "import sys,venv,ensurepip;sys.exit(0 if (3,10)<=sys.version_info[:2]<=(3,13) else 1)" >nul 2>nul
if errorlevel 1 exit /b 0
for /f "delims=" %%P in ('%~1 -c "import sys;print(sys.executable)"') do set "PYEXE=%%P"
exit /b 0
