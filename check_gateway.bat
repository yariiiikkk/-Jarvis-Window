@echo off
cd /d "%~dp0"
if exist venv\Scripts\python.exe (venv\Scripts\python.exe jarvis.pyw --gatewaytest) else (py -3.12 jarvis.pyw --gatewaytest)
pause
