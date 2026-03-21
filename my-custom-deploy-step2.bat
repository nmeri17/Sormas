@echo off
REM ============================================================
REM DEBUG: SORMAS DEPLOY STEP 2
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

set "PAYARA_HOME=%USERPROFILE%/Downloads/payara-5.2022.5/payara5"
echo [DEBUG] PAYARA_HOME = %PAYARA_HOME%
if not exist "%PAYARA_HOME%" (
    echo [ERROR] Payara not found at %PAYARA_HOME%
    pause
    exit /b 1
)
echo [DEBUG] Payara folder exists.

set "ASADMIN=%PAYARA_HOME%\bin\asadmin.bat"
echo [DEBUG] asadmin.bat = %ASADMIN%
if not exist "%ASADMIN%" (
    echo [ERROR] asadmin.bat NOT FOUND!
    pause
    exit /b 1
)
echo [DEBUG] asadmin.bat found.

REM --- Copy specific login HTML templates ---
set "SRC_DIR=%CD%\sormas-base\setup"
set "CUSTOM_DIR=%PAYARA_HOME%\glassfish\domains\domain1\custom"

if not exist "%CUSTOM_DIR%" (
    echo [INFO] Creating custom directory: %CUSTOM_DIR%
    mkdir "%CUSTOM_DIR%"
)

for %%F in (loginsidebar.html loginsidebar-header.html logindetails.html) do (
    if not exist "%CUSTOM_DIR%\%%F" (
        echo [INFO] Copying %%F to custom directory...
        copy /Y "%SRC_DIR%\%%F" "%CUSTOM_DIR%" >nul
    ) else (
        echo [SKIP] %%F already exists in custom directory.
    )
)

REM --- relative path needed here ---
set "SORMAS_PROPS_FILE=%PAYARA_HOME%/glassfish/domains/domain1/config/sormas.properties"

REM --- Local Postgres config ---
set "PG_USER=sormas_user"
set "PG_PASSWORD=12345"
set "PG_DB=sormas"
set "PG_HOST=localhost"
set "PG_PORT=5432"
set "PG_SSL=disable"

echo [DEBUG] Creating JNDI...

REM ============================================================
REM Optional DB and JDBC reset before deployment
REM ============================================================

REM Ensure TEMP exists
if not defined TEMP set "TEMP=%USERPROFILE%\AppData\Local\Temp"

set "TEMP_LIST=%TEMP%\asadmin_!RANDOM!.tmp"

REM ============================================================
REM FULL RESET (y/n)
REM ============================================================
set /p RESET_JDBC="Reset DB + JDBC + JNDI? (y/n): "

if /I "%RESET_JDBC%"=="y" (

    REM === DELETE JDBC RESOURCE (NO PIPE) ===
    >"%TEMP_LIST%" 2>&1 call "%ASADMIN%" list-jdbc-resources
    findstr /i /c:"jdbc/sormas" "%TEMP_LIST%" >nul
    if not errorlevel 1 (
        echo [DELETE] jdbc/sormas
        call "%ASADMIN%" delete-jdbc-resource jdbc/sormas
        if errorlevel 1 ( echo [WARN] Delete failed ) else ( echo [OK] Deleted )
    ) else (
        echo [SKIP] No jdbc/sormasDataPool
    )
    del "%TEMP_LIST%"

    REM === DELETE POOL (NO PIPE) ===
    >"%TEMP_LIST%" 2>&1 call "%ASADMIN%" list-jdbc-connection-pools
    findstr /i /c:"sormasDataPool" "%TEMP_LIST%" >nul
    if not errorlevel 1 (
        echo [DELETE] pool
        call "%ASADMIN%" delete-jdbc-connection-pool --cascade=true sormasDataPool
        if errorlevel 1 ( echo [WARN] Pool delete failed ) else ( echo [OK] Deleted )
    ) else (
        echo [SKIP] No pool
    )
    del "%TEMP_LIST%"

    REM === DELETE CUSTOM (NO PIPE) ===
    >"%TEMP_LIST%" 2>&1 call "%ASADMIN%" list-custom-resources
    findstr /i /c:"sormas/Properties" "%TEMP_LIST%" >nul
    if not errorlevel 1 (
        echo [DELETE] custom
        call "%ASADMIN%" delete-custom-resource sormas/Properties
        if errorlevel 1 ( echo [WARN] Custom delete failed ) else ( echo [OK] Deleted )
    ) else (
        echo [SKIP] No custom
    )
    del "%TEMP_LIST%"

    REM === CREATE POOL ===
    echo [CREATE] Pool
    call "%ASADMIN%" create-jdbc-connection-pool --datasourceclassname org.postgresql.ds.PGSimpleDataSource --restype javax.sql.DataSource --property user=%PG_USER%:password=%PG_PASSWORD%:DatabaseName=%PG_DB%:ServerName=%PG_HOST%:PortNumber=%PG_PORT%:sslmode=%PG_SSL% sormasDataPool
    if errorlevel 1 ( echo [FATAL] Pool failed & pause & exit /b 1 )

    REM === PING ===
    echo [PING] Testing pool...
    call "%ASADMIN%" ping-connection-pool sormasDataPool
    if errorlevel 1 ( echo [FATAL] DB unreachable & pause & exit /b 1 )
    echo [OK] Connected

    REM === CREATE RESOURCE ===
    echo [CREATE] jdbc/sormas
    call "%ASADMIN%" create-jdbc-resource --connectionpoolid sormasDataPool jdbc/sormas
    if errorlevel 1 ( echo [FATAL] Resource failed & pause & exit /b 1 )
    echo [OK] Created

    REM === CREATE CUSTOM + VERIFY (NO PIPE) ===
    echo [CREATE] sormas/Properties
    call "%ASADMIN%" create-custom-resource --restype java.util.Properties --factoryclass org.glassfish.resources.custom.factory.PropertiesFactory --property "org.glassfish.resources.custom.factory.PropertiesFactory.fileName=${com.sun.aas.instanceRoot}/config/sormas.properties" sormas/Properties
    if errorlevel 1 ( echo [FATAL] Custom failed & pause & exit /b 1 )

    REM === DB RESET ===
    echo [DB] Resetting...
    call "%CD%\create-sormas-db.bat"
    if errorlevel 1 ( echo [FATAL] DB failed & pause & exit /b 1 )

    echo [RECONNECT] Waiting for Payara admin port 4848 to come back...
    :RECONNECT
    rem we're delaying for some seconds cuz after db connection, payara is momentarily disengaged. so we attempt to re-establish connection to avoid failure of further commands eg deployment. adjust timeout as necessary
    ping 127.0.0.1 -n 6 >nul

    call "%ASADMIN%" list-domains >nul 2>&1
    if errorlevel 1 (
        echo [WAIT] Still waiting for domain1 (admin port not responding yet^)...
        goto RECONNECT
    )
    echo [OK] Payara admin port is back online!

    echo [SUCCESS] Reset complete
) else (
    echo [INFO] Skipping reset
)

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

rem call "%CD%/seed-admin"

echo Open: http://localhost:8080/sormas-ui
echo [SUCCESS] Default admin user ensured: admin / 12345
pause