@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

rem --- 쓸 수 있는 Python 찾기 (3.10 이상, free-threaded 빌드 제외)
rem     python3.13t 같은 free-threaded 빌드는 Pillow 등의 설치 파일이 없어 설치가 실패한다.
set "PY="
call :try py -3.13
call :try py -3.12
call :try py -3.11
call :try py -3.10
call :try py -3.14
call :try py -3
call :try python
for /d %%D in ("C:\Python\Python3*" "%LocalAppData%\Programs\Python\Python3*" "%ProgramFiles%\Python3*") do call :try "%%D\python.exe"

if not defined PY (
  echo [오류] 사용할 수 있는 Python을 찾지 못했습니다.
  echo        Python 3.10 이상의 일반 빌드가 필요합니다. free-threaded 빌드 python3.13t 는 쓸 수 없습니다.
  echo        https://www.python.org/downloads/ 에서 설치한 뒤 다시 실행하세요.
  pause
  exit /b 1
)

echo 사용할 Python: %PY%
%PY% --version

rem --- 기존 가상환경이 맞지 않는 Python으로 만들어졌으면 지우고 다시 만든다
if not exist ".venv\Scripts\python.exe" goto :mkvenv
call :isgood ".venv\Scripts\python.exe"
if not errorlevel 1 goto :install
echo 기존 .venv 가 맞지 않는 Python으로 만들어져 다시 만듭니다.
rmdir /s /q .venv

:mkvenv
%PY% -m venv .venv
if errorlevel 1 goto :fail

:install
".venv\Scripts\python.exe" -m pip install --upgrade pip >nul
".venv\Scripts\python.exe" -m pip install -e ".[dev]"
if errorlevel 1 goto :fail
echo.
echo 설치 완료. run.bat 으로 실행하세요.
exit /b 0

:fail
echo [오류] 설치에 실패했습니다. 위 메시지를 확인하세요.
pause
exit /b 1

:try
if defined PY exit /b 0
call :isgood %*
if not errorlevel 1 set "PY=%*"
exit /b 0

:isgood
%* -c "import sys, sysconfig; sys.exit(0 if sys.version_info[:2] >= (3, 10) and not sysconfig.get_config_var('Py_GIL_DISABLED') else 1)" >nul 2>nul
exit /b %errorlevel%
