@echo off
setlocal
cd /d "%~dp0"

set "CFDPOST=cfdpost.exe"
where cfdpost.exe >nul 2>&1
if errorlevel 1 (
    if exist "C:\Program Files\ANSYS Inc\v251\CFD-Post\bin\cfdpost.exe" (
        set "CFDPOST=C:\Program Files\ANSYS Inc\v251\CFD-Post\bin\cfdpost.exe"
    ) else (
        echo [ERROR] cfdpost.exe not found. Please check ANSYS 2025 R1 path.
        pause
        exit /b 1
    )
)

echo Running CFD-Post batch script...
"%CFDPOST%" -batch "%~dp0extract_channel_flow.cse"
if errorlevel 1 (
    echo [ERROR] CFD-Post batch failed.
    pause
    exit /b 1
)

echo.
echo Finished! Output: "%~dp0channel_massflow_4cases.csv"
pause
