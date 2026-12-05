@echo off
setlocal
cd /d "%~dp0"
chcp 65001 >nul
set "PYTHONUTF8=1"
set "PYTHONIOENCODING=utf-8"
set "PYEXE="
call :probe "%LOCALAPPDATA%\Programs\Python\Python311\python.exe"
if defined PYEXE goto run
for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python3*") do if not defined PYEXE call :probe "%%~fD\python.exe"
if defined PYEXE goto run
for /d %%D in ("%ProgramFiles%\Python3*") do if not defined PYEXE call :probe "%%~fD\python.exe"
if defined PYEXE goto run
for /f "delims=" %%P in ('py -3 -c "import sys; print(sys.executable)" 2^>nul') do if not defined PYEXE call :probe "%%P"
if defined PYEXE goto run
for /f "delims=" %%P in ('where python 2^>nul') do if not defined PYEXE call :probe "%%P"
if defined PYEXE goto run
echo ERROR: Python 3.9 or newer not found. Run Python by its full path.
pause
exit /b 1
:probe
if not exist "%~1" exit /b 0
set "CANDIDATE=%~1"
if /i not "%CANDIDATE:WindowsApps=%"=="%CANDIDATE%" exit /b 0
"%~1" -c "import sys; sys.exit(0 if sys.version_info[:2] >= (3,9) and sys.version_info[0] == 3 else 1)" >nul 2>nul
if errorlevel 1 exit /b 0
set "PYEXE=%~1"
exit /b 0
:run
"%PYEXE%" -c "import sys; print(sys.executable); print(sys.version)"
"%PYEXE%" -m py_compile server.py
if errorlevel 1 goto failed
"%PYEXE%" server.py --check
set "RC=%ERRORLEVEL%"
pause
exit /b %RC%
:failed
echo ERROR: Cannot compile server.py.
pause
exit /b 1
