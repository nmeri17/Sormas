@echo off
REM ============================================================
REM  SORMAS – PORTABLE POSTGRESQL 16 + DB SETUP (Windows)
REM  One-time setup: starts DB, creates user/DB, runs SQL
REM ============================================================

setlocal EnableDelayedExpansion

REM ==============================
REM  CONFIG: PORTABLE POSTGRES
REM ==============================
set "PG_HOME=%USERPROFILE%\Downloads\postgresql-16.1-1-windows-x64-lite\postgresql-16.1-1-windows-x64-lite\pgsql"
set "PG_BIN=%PG_HOME%\bin"
set "PG_DATA=%PG_HOME%\data"
set "SQL_FILE=%CD%\setup_sormas.sql"

REM --- Validate paths ---
if not exist "%PG_BIN%\psql.exe" (
    echo [ERROR] psql.exe not found in "%PG_BIN%"
    echo         Check PG_HOME path.
    pause
    exit /b 1
)
if not exist "%SQL_FILE%" (
    echo [ERROR] SQL file not found: "%SQL_FILE%"
    pause
    exit /b 1
)

REM --- Add to PATH ---
set "PATH=%PG_BIN%;%PATH%"

REM ==============================
REM  1. START POSTGRES (if not running)
REM ==============================
echo.
echo [1] Checking PostgreSQL server status...

"%PG_BIN%\pg_ctl.exe" -D "%PG_DATA%" status >nul 2>&1
if errorlevel 1 (
    REM --- Handle stale PID ---
    if exist "%PG_DATA%\postmaster.pid" (
        echo [INFO] Removing stale postmaster.pid...
        del "%PG_DATA%\postmaster.pid" 2>nul
    )
    echo [INFO] Starting PostgreSQL server...
    "%PG_BIN%\pg_ctl.exe" -D "%PG_DATA%" start -w -l "%PG_DATA%\logfile"
    if errorlevel 1 (
        echo [ERROR] Failed to start PostgreSQL. Check logfile in %PG_DATA%
        pause
        exit /b 1
    )
    timeout /t 3 >nul
) else (
    echo [INFO] PostgreSQL already running.
)

REM ==============================
REM  2. RUN SQL SETUP (via file)
REM ==============================
echo.
echo [2] Running database setup from %SQL_FILE%...

"%PG_BIN%\psql.exe" -U postgres -d postgres -f "%SQL_FILE%" > "%CD%\setup-db.log" 2>&1
if errorlevel 1 (
    echo [ERROR] SQL setup failed. See setup-db.log
    type "%CD%\setup-db.log"
    pause
    exit /b 1
)

REM ==============================
REM  3. VERIFY DB & EXTENSION
REM ==============================
echo.
echo [3] Verifying database and extension...

REM Check DB exists
"%PG_BIN%\psql.exe" -U postgres -d postgres -c "SELECT 1 FROM pg_database WHERE datname='sormas';" | findstr 1 >nul
if errorlevel 1 (
    echo [ERROR] Database 'sormas' was not created.
    pause
    exit /b 1
)

REM Check pg_trgm
"%PG_BIN%\psql.exe" -U postgres -d sormas -c "SELECT extname FROM pg_extension WHERE extname='pg_trgm';" | findstr pg_trgm >nul
if errorlevel 1 (
    echo [WARN] pg_trgm not installed. Installing now...
    "%PG_BIN%\psql.exe" -U postgres -d sormas -c "CREATE EXTENSION IF NOT EXISTS pg_trgm;"
)

REM ==============================
REM  SUCCESS
REM ==============================
echo.
echo ============================================================
echo [SUCCESS] SORMAS database is READY!
echo.
echo    DB: sormas
echo    User: sormas_user / 12345
echo    Server: localhost:5432
echo.
echo    Now run:
echo       deploy.bat ^<module^>
echo       my-custom-deploy-step3.bat ^<module^>
echo.
echo    Open: http://localhost:8080/sormas-ui
echo    Login: admin ^/ sormas
echo ============================================================
pause
