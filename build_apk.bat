@echo off
setlocal
cd /d "%~dp0"
echo ==========================================
echo   MMA Coach - APK builder
echo ==========================================

where flutter >nul 2>nul
if errorlevel 1 if exist "%~dp0..\env.bat" call "%~dp0..\env.bat"
where flutter >nul 2>nul
if errorlevel 1 (
  echo [ERROR] flutter was not found. Run your env.bat first, then run this file again.
  pause
  exit /b 1
)

if not exist "android\app\src\main\AndroidManifest.xml" (
  echo [1/4] Creating Android project files...
  call flutter create --platforms=android --org com.mmacoach --project-name mma_coach --no-pub .
  if errorlevel 1 goto fail
  if exist "test" rmdir /s /q "test"
)

echo [2/4] Setting app name and icon...
for %%D in (mdpi hdpi xhdpi xxhdpi xxxhdpi) do (
  if exist "android\app\src\main\res\mipmap-%%D" copy /y "android_icons\mipmap-%%D.png" "android\app\src\main\res\mipmap-%%D\ic_launcher.png" >nul
)
powershell -NoProfile -ExecutionPolicy Bypass -File "tools\fix_label.ps1"

echo [3/4] Getting packages (offline)...
call flutter pub get --offline
if errorlevel 1 call flutter pub get
if errorlevel 1 goto fail

echo [4/4] Building release APK...
call flutter build apk --release
if errorlevel 1 goto fail

copy /y "build\app\outputs\flutter-apk\app-release.apk" "MMA_Coach.apk" >nul
echo.
echo DONE!  Your APK is here:  %~dp0MMA_Coach.apk
pause
exit /b 0

:fail
echo.
echo [ERROR] Build failed. Copy the red error lines above and send them.
pause
exit /b 1
