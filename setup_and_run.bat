@echo off
setlocal
cd /d "%~dp0"
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter SDK not found. Install Flutter and add flutter\bin to PATH.
  pause
  exit /b 1
)
if not exist android (
  flutter create --platforms=android --project-name nabadwip_darshan .
  if errorlevel 1 goto failed
)
flutter pub get
if errorlevel 1 goto failed
flutter run
if errorlevel 1 goto failed
exit /b 0
:failed
echo Setup or run failed. Please check the Flutter error shown above.
pause
exit /b 1
