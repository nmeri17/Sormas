@echo off
REM ============================================================
REM My Custom Deploy Step 2: JDBC Setup (Aiven + NO DOWNLOAD)
REM ============================================================

setlocal enabledelayedexpansion

if "%~1"=="" (
    echo [ERROR] No module name provided.
    echo Usage: %~nx0 ^<module-name^>
    pause
    exit /b 1
)
set "MODULE_NAME=%~1"
set "PAYARA_HOME=%USERPROFILE%\Downloads\payara-5.2022.5\payara5"

echo ============================================================
echo [INFO] Starting JDBC setup for %MODULE_NAME% (Aiven Cloud DB)
echo ============================================================

REM --- JDBC Connection Pool (uses built-in PostgreSQL driver) ---
echo [INFO] Checking for existing JDBC pool...
call "%PAYARA_HOME%\bin\asadmin.bat" list-jdbc-connection-pools | findstr /i "SormasPool" >nul
if errorlevel 1 (
    echo [INFO] Creating SormasPool using Payara's built-in PostgreSQL driver...
    "%PAYARA_HOME%\bin\asadmin.bat" create-jdbc-connection-pool ^
        --datasourceclassname org.postgresql.Driver ^
        --restype javax.sql.XADataSource ^
        --property ^
        URL="jdbc:postgresql://pg-31a051fa-sormos.f.aivencloud.com:28909/defaultdb?sslmode=require"^
        :user=avnadmin^
        :password=AVNS_UvXQY5MlmF1cxyGS9Yw SormasPool
) else (
    echo [INFO] JDBC pool SormasPool already exists.
)

REM --- Test connection ---
echo [INFO] Pinging database (this may take 10-20 seconds)...
call "%PAYARA_HOME%\bin\asadmin.bat" ping-connection-pool SormasPool
if errorlevel 1 (
    echo [ERROR] Cannot connect to Aiven DB!
    echo [TIPS] 
    echo   - Check internet
    echo   - Allow Payara server IP in Aiven firewall
    echo   - Try: telnet pg-31a051fa-sormos.f.aivencloud.com 28909
    pause
    exit /b 1
) else (
    echo [INFO] Database connection OK!
)

REM --- JDBC Resource (SORMAS expects this name) ---
echo [INFO] Checking for jdbc/sormasDataPool...
call "%PAYARA_HOME%\bin\asadmin.bat" list-jdbc-resources | findstr /i "jdbc/sormasDataPool" >nul
if errorlevel 1 (
    echo [INFO] Creating JDBC resource jdbc/sormasDataPool...
    "%PAYARA_HOME%\bin\asadmin.bat" create-jdbc-resource --connectionpoolid SormasPool jdbc/sormasDataPool
) else (
    echo [INFO] JDBC resource already exists.
)

echo ============================================================
echo [INFO] JDBC setup complete! NO DOWNLOADS NEEDED
echo Now run: my-custom-deploy-step3.bat %MODULE_NAME%
echo ============================================================
pause
endlocal