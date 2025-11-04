@echo off
REM ============================================================
REM DEBUG: SORMAS DEPLOY STEP 3 (FIND THE KILLER)
REM ============================================================

setlocal EnableDelayedExpansion

if "%~1"=="" (
    echo [ERROR] No module name provided!
    echo [USAGE] %~nx0 ^<module-name^>
    pause
    exit /b 1
)
set "MODULE_NAME=%~1"
echo [DEBUG] Module: %MODULE_NAME%

set "PAYARA_HOME=%USERPROFILE%\Downloads\payara-5.2022.5\payara5"
echo [DEBUG] PAYARA_HOME = %PAYARA_HOME%
if not exist "%PAYARA_HOME%" (
    echo [ERROR] Payara not found at %PAYARA_HOME%
    pause
    exit /b 1
)
echo [DEBUG] Payara folder exists.

REM --- 3. Check asadmin.bat ---
set "ASADMIN=%PAYARA_HOME%\bin\asadmin.bat"
echo [DEBUG] asadmin.bat = %ASADMIN%
if not exist "%ASADMIN%" (
    echo [ERROR] asadmin.bat NOT FOUND!
    pause
    exit /b 1
)
echo [DEBUG] asadmin.bat found.

REM --- relative path needed here ---
set "SORMAS_PROPS_FILE_UNIX=/Downloads/payara-5.2022.5/payara5/glassfish/domains/domain1/config/sormas.properties"
echo [DEBUG] Creating JNDI...
call "%ASADMIN%" delete-custom-resource sormas/Properties >nul 2>&1
call "%ASADMIN%" create-custom-resource ^
    --restype java.util.Properties ^
    --factoryclass org.glassfish.resources.custom.factory.PropertiesFactory ^
    --property file^="%SORMAS_PROPS_FILE_UNIX%" ^
    sormas/Properties
if errorlevel 1 (
    echo [ERROR] JNDI creation failed!
    pause
    exit /b 1
)
echo [DEBUG] JNDI created.

echo [DEBUG] Looking for artifact...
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

echo [DEBUG] Deploying: !DEPLOY_PATH!
call "%ASADMIN%" deploy --force "!DEPLOY_PATH!"
if errorlevel 1 (
    echo [ERROR] DEPLOY FAILED!
    pause
    exit /b 1
)

echo.
echo [SUCCESS] %MODULE_NAME% DEPLOYED!
echo Open: http://localhost:8080/sormas-ui
echo Login: admin / sormas
echo.
pause