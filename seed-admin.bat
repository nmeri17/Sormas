@echo off
REM ============================================================
REM  Ensure default admin user exists after deployment
REM ============================================================

setlocal EnableDelayedExpansion

echo [INFO] Ensuring default admin user (admin / 12345)...

set "PG_HOME=%USERPROFILE%\Downloads\postgresql-16.1-1-windows-x64-lite\postgresql-16.1-1-windows-x64-lite\pgsql"
set "PG_BIN=%PG_HOME%\bin"
set "PG_DB=sormas"
set "PG_USER=sormas_user"

if not exist "%PG_BIN%\psql.exe" (
    echo [ERROR] psql.exe not found at "%PG_BIN%"
    pause
    exit /b 1
)

"%PG_BIN%\psql.exe" -U %PG_USER% -d %PG_DB% -f "%CD%\seed-admin.sql"

if errorlevel 1 (
    echo [ERROR] Failed to create/update admin user in database %PG_DB%!
    pause
    exit /b 1
)

echo [INFO] Default admin user ensured successfully.