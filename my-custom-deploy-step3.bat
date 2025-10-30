@echo off
REM ============================================================
REM My Custom Deploy Step 3: Deployment continuation (with SORMAS fix)
REM ============================================================

setlocal EnableDelayedExpansion

if "%~1"=="" (
    echo [ERROR] No module name provided.
    echo Usage: %~nx0 ^<module-name^>
    pause
    exit /b 1
)
set "MODULE_NAME=%~1"

REM --- Payara location -------------------------------------------------
set "PAYARA_HOME=%USERPROFILE%\Downloads\payara-5.2022.5\payara5"

REM --- Domain and resource setup ---------------------------------------
set "DOMAIN_NAME=domain1"
set "DOMAIN_CONFIG=%PAYARA_HOME%\glassfish\domains\%DOMAIN_NAME%\config"
set "SORMAS_PROPS_FILE=%DOMAIN_CONFIG%\sormas.properties"

REM --- FULL SORMAS.PROPERTIES (WITH DB + devMode) ----------------------
echo [INFO] Ensuring full sormas.properties with Aiven DB...
(
    echo # ============================================================
    echo # SORMAS Configuration (Auto-Generated with Aiven DB)
    echo # ============================================================
    echo country.name=NG
    echo country.locale=en-NG
    echo authentication.provider=CUSTOM
    echo smtp.host=localhost
    echo smtp.port=25
    echo smtp.from=no-reply@sormas.local
    echo system.instance.name=SORMAS-NG
    echo system.base.url=http://localhost:8080/sormas-ui
    echo devMode=true
    echo db.url=jdbc:postgresql://pg-31a051fa-sormos.f.aivencloud.com:28909/defaultdb?sslmode=require
    echo db.user=avnadmin
    echo db.password=AVNS_UvXQY5MlmF1cxyGS9Yw
) > "%SORMAS_PROPS_FILE%"

REM --- Start domain if needed -------------------------------------------
echo [INFO] Checking Payara domain status...
call "%PAYARA_HOME%\bin\asadmin.bat" list-domains | findstr /i "%DOMAIN_NAME% running" >nul
if errorlevel 1 (
    echo [INFO] Starting domain...
    call "%PAYARA_HOME%\bin\asadmin.bat" start-domain %DOMAIN_NAME%
) else (
    echo [INFO] Domain already running.
)

REM --- Detect deployable artifact ----------------------------------------
set "WAR_PATH=%cd%\%MODULE_NAME%\target\%MODULE_NAME%.war"
set "JAR_PATH=%cd%\%MODULE_NAME%\target\%MODULE_NAME%.jar"
set "EAR_PATH=%cd%\%MODULE_NAME%\target\%MODULE_NAME%.ear"
set "DEPLOY_PATH="

if exist "%WAR_PATH%" (
    set "DEPLOY_PATH=%WAR_PATH%"
    echo [INFO] WAR file detected: !DEPLOY_PATH!
) else if exist "%JAR_PATH%" (
    set "DEPLOY_PATH=%JAR_PATH%"
    echo [INFO] JAR file detected: !DEPLOY_PATH!
) else if exist "%EAR_PATH%" (
    set "DEPLOY_PATH=%EAR_PATH%"
    echo [INFO] EAR file detected: !DEPLOY_PATH!
)

if not defined DEPLOY_PATH (
    echo [ERROR] No WAR, EAR or JAR found for module %MODULE_NAME%.
    pause
    exit /b 1
)

echo ============================================================
echo [INFO] Deploying %MODULE_NAME% from:
echo   !DEPLOY_PATH!
echo ============================================================

REM --- Deploy (force overwrite) -----------------------------------------
call "%PAYARA_HOME%\bin\asadmin.bat" deploy --force "!DEPLOY_PATH!"
if errorlevel 1 (
    echo [ERROR] Deployment failed!
    pause
    exit /b 1
)

echo.
echo =====================================================
echo [SUCCESS] %MODULE_NAME% deployed successfully!
echo Access it at: http://localhost:8080/%MODULE_NAME%
echo =====================================================
pause
endlocal