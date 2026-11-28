@echo off
setlocal
rem ===== MacCtrl build script (no .NET SDK required) =====

set "ROOT=%~dp0"
set "CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" (
    echo [ERROR] csc.exe not found. Please make sure .NET Framework 4.x is installed.
    pause
    exit /b 1
)

tasklist /FI "IMAGENAME eq MacCtrl.exe" 2>nul | findstr /I /C:"MacCtrl.exe" >nul
if not errorlevel 1 (
    echo [WARN] MacCtrl.exe is running. Quit it from the tray icon first.
    pause
    exit /b 1
)

set "ICON=%ROOT%icon.png"
if not exist "%ICON%" (
    echo [ERROR] icon.png not found: %ICON%
    pause
    exit /b 1
)

echo Generating app.ico from icon.png...
powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%make-icon.ps1"
if errorlevel 1 (
    echo [ERROR] Failed to generate app.ico.
    pause
    exit /b 1
)
set "ICO=%ROOT%app.ico"

echo Building MacCtrl...
"%CSC%" /nologo /target:winexe /platform:anycpu /optimize+ /codepage:65001 /out:"%ROOT%MacCtrl.exe" /r:System.dll /r:System.Windows.Forms.dll /r:System.Drawing.dll /resource:"%ICON%" /win32icon:"%ICO%" "%ROOT%Program.cs"

if errorlevel 1 (
    echo [ERROR] Build failed.
) else (
    echo [OK] Built: %ROOT%MacCtrl.exe
)
pause
