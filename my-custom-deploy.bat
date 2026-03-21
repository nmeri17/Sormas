@echo off
REM ============================================================
REM  SORMAS Module Build & Deploy Script (Windows CLI)
REM ============================================================

REM --- Check argument ---
if "%~1"=="" (
    echo [ERROR] No module name provided.
    echo Usage: my-custom-deploy.bat ^<module-name^>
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

call "java" -version
call "javac" -version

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

set "ASADMIN=%PAYARA_HOME%\bin\asadmin.bat"
echo.
echo Stopping Payara (if running)...
call "%ASADMIN%" stop-domain domain1 >nul 2>&1
if errorlevel 1 (
    echo [INFO] Domain was not running or already stopped.
) else (
    echo [INFO] Domain stopped successfully.
)

set "DOMAIN_CONFIG=%PAYARA_HOME%\glassfish\domains\domain1\config"
echo [DEBUG] Config path: %DOMAIN_CONFIG%
if not exist "%DOMAIN_CONFIG%" (
    echo [ERROR] Domain config folder missing!
    pause
    exit /b 1
)
set "SORMAS_PROPS_FILE=%DOMAIN_CONFIG%\sormas.properties"
echo [DEBUG] Props file: %SORMAS_PROPS_FILE%

REM --- Local Postgres config ---
set "PG_USER=sormas_user"
set "PG_PASSWORD=12345"
set "PG_DB=sormas"
set "PG_HOST=localhost"
set "PG_PORT=5432"
set "PG_SSL=disable"

echo [DEBUG] Writing sormas.properties...
> "%SORMAS_PROPS_FILE%" (
    echo country.name=NG
    echo country.locale=en-NG
    echo authentication.provider=CUSTOM
    echo devMode=true
    echo generateDemoData=true
    echo db.url=jdbc:postgresql://%PG_HOST%:%PG_PORT%/%PG_DB%^?user=%PG_USER%^&password=%PG_PASSWORD%^&sslmode=%PG_SSL%
)
if not exist "%SORMAS_PROPS_FILE%" (
    echo [ERROR] Failed to write properties file!
    pause
    exit /b 1
)
echo [DEBUG] Properties written.

REM --- Start Payara in a separate window using the JAVA_HOME already set ---
echo [INFO] Starting Payara domain in a separate window...
start "" cmd /k "set PATH=%JAVA_HOME%\bin;%PATH% && echo [INFO] Java version: && java -version && "%ASADMIN%" start-domain domain1"

echo ============================================================
echo [INFO] Payara started (fire-and-forget). 
echo Now run my-custom-deploy-step2.bat %MODULE_NAME% to complete deployment.
echo ============================================================
pause