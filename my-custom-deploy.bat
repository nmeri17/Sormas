@echo off
REM ============================================================
REM  SORMAS Module Build & Deploy Script (Windows CLI)
REM ============================================================

REM --- Check argument ---
if "%~1"=="" (
    echo [ERROR] No module name provided.
    echo Usage: deploy.bat ^<module-name^>
    pause
    exit /b 1
)
set "MODULE_NAME=%~1"

echo.
echo =====================================================
echo Module provided: %MODULE_NAME%
echo =====================================================

REM --- Detect Java Home ---
set "JAVA_HOME=C:\\Program Files\\Java\\jdk-11"
if not defined JAVA_HOME (
    echo [ERROR] JAVA_HOME is not set in system environment variables.
    pause
    exit /b 1
)
if not exist "%JAVA_HOME%\bin\javac.exe" (
    echo [ERROR] JAVA_HOME does not contain javac. Must point to JDK.
    pause
    exit /b 1
)
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo [INFO] Using JAVA_HOME=%JAVA_HOME%

REM --- Payara configuration ---
REM set "PAYARA_HOME=%USERPROFILE%\Downloads\payara-6.2025.10\payara6"
set "PAYARA_HOME=%USERPROFILE%\Downloads\payara-5.2022.5\payara5"

REM --- Verify module exists ---
if not exist "%cd%\%MODULE_NAME%" (
    echo [ERROR] Module "%MODULE_NAME%" not found in %cd%.
    pause
    exit /b 1
)

REM --- Optional build step ---
echo.
set /p BUILD_CHOICE=Do you want to rebuild the module before deployment? (y/n): 
if /i "%BUILD_CHOICE%"=="y" (
    echo [INFO] Rebuilding module %MODULE_NAME%...
    pushd "%cd%\%MODULE_NAME%"
    call "%cd%\mvnw.cmd" clean install -DskipTests
    if errorlevel 1 (
        echo [ERROR] Build failed!
        popd
        pause
        exit /b 1
    )
    popd
) else (
    echo [INFO] Skipping build step...
)

REM --- Stop Payara domain (ignore errors) ---
echo.
echo Stopping Payara (if running)...
cmd /c ""%PAYARA_HOME%\bin\asadmin.bat" stop-domain domain1" || echo [INFO] Domain was not running.

REM --- Start Payara in a separate window ---
echo [INFO] Starting Payara domain in a separate window...
start "" cmd /c "%PAYARA_HOME%\bin\asadmin.bat start-domain domain1"

echo ============================================================
echo [INFO] Payara started (fire-and-forget). 
echo Now run my-custom-deploy-step2.bat %MODULE_NAME% to complete deployment.
echo ============================================================
pause