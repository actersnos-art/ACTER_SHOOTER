@echo off
setlocal
cd /d "%~dp0"
if not defined GODOT set "GODOT=godot"
"%GODOT%" --version >nul 2>&1
if errorlevel 1 (
  echo Godot not found. Set GODOT to the full path of the Godot executable.
  exit /b 1
)
if not exist builds mkdir builds
"%GODOT%" --headless --editor --path "%CD%" --import --quit
if errorlevel 1 exit /b 1
set "PRESET=Android"
set "DEST=builds/ACTER_SHOOTER.apk"
if /i "%~1"=="Windows" (
  set "PRESET=Windows"
  set "DEST=builds/ACTER_SHOOTER.exe"
)
"%GODOT%" --headless --path "%CD%" --export-debug "%PRESET%" "%DEST%"
if errorlevel 1 exit /b 1
echo Exported %DEST%
exit /b 0