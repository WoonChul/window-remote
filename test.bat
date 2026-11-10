@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" goto :setup
".venv\Scripts\python.exe" -c "import aiohttp, PIL, pytest" >nul 2>nul
if not errorlevel 1 goto :run

:setup
call setup.bat
if errorlevel 1 exit /b 1

:run
".venv\Scripts\python.exe" -m pytest -q %*
pause
