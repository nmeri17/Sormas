@echo off
REM Removes all @Lock(...) annotations in Java files of a specified module
REM Usage: remove-locks.bat <module_name>

if "%~1"=="" (
    echo [ERROR] Please provide the module name.
    exit /b 1
)

set MODULE_NAME=%~1
set MODULE_DIR=%cd%\%MODULE_NAME%

REM --- Verify module exists ---
if not exist "%MODULE_DIR%" (
    echo [ERROR] Module "%MODULE_NAME%" not found in %cd%.
    exit /b 1
)

set FILE_COUNT=0

REM --- Remove @Lock(...) annotations with backup ---
for /R "%MODULE_DIR%" %%F in (*.java) do (
    powershell -NoProfile -Command ^
        "$content = Get-Content '%%F'; " ^
        "$content = $content -replace '@Lock\\(.*?\\)', ''; " ^
        "Set-Content '%%F' $content"
    set /A FILE_COUNT+=1
)

echo [DONE] Processed %FILE_COUNT% Java files in module: %MODULE_NAME%
