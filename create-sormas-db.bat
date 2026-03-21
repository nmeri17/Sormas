@echo off
REM ============================================================
REM  SORMAS DATABASE SETUP (AUTO)
REM  Nukes existing DB and recreates cleanly (no prompts)
REM ============================================================

setlocal EnableDelayedExpansion

REM --- CONFIG ---
set "PG_HOME=%USERPROFILE%\Downloads\postgresql-16.1-1-windows-x64-lite\postgresql-16.1-1-windows-x64-lite\pgsql"
set "PG_BIN=%PG_HOME%\bin"

set "DB_NAME=sormas"
set "DB_USER=sormas_user"
set "DB_PASS=12345"

echo [INFO] Using PostgreSQL at %PG_HOME%

if not exist "%PG_BIN%\psql.exe" (
    echo [ERROR] psql.exe not found at "%PG_BIN%"
    pause
    exit /b 1
)

REM --- Generate setup SQL ---
set "SQL_FILE=%CD%\setup_sormas.sql"
echo [DEBUG] Writing SQL to %SQL_FILE%

> "%SQL_FILE%" (
    echo DROP DATABASE IF EXISTS %DB_NAME%;
    echo DROP USER IF EXISTS %DB_USER%;
    echo CREATE USER %DB_USER% WITH PASSWORD '%DB_PASS%' CREATEDB;
    echo CREATE DATABASE %DB_NAME% WITH OWNER = %DB_USER% ENCODING = 'UTF8';
    echo \connect %DB_NAME%;
    echo CREATE OR REPLACE PROCEDURAL LANGUAGE plpgsql;
    echo ALTER PROCEDURAL LANGUAGE plpgsql OWNER TO %DB_USER%;
    echo CREATE EXTENSION IF NOT EXISTS pg_trgm;
    echo CREATE EXTENSION IF NOT EXISTS pgcrypto;
    echo CREATE EXTENSION IF NOT EXISTS unaccent;
    echo GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO %DB_USER%;
    echo -- ADD THIS: Enable prepared transactions for Liquibase migrations (fixes rollback^)
    echo ALTER SYSTEM SET max_prepared_transactions = 64;
    echo SELECT pg_reload_conf(^);
)

REM --- Execute SQL ---
echo [INFO] Reinitializing database "%DB_NAME%" ...
"%PG_BIN%\psql.exe" -U postgres -d postgres -f "%SQL_FILE%" > "%CD%\setup-db.log" 2>&1
if errorlevel 1 (
    echo [ERROR] Database setup failed! Check setup-db.log for details.
    type "%CD%\setup-db.log"
    pause
    exit /b 1
)

echo [SUCCESS] Database "%DB_NAME%" reset and ready.
exit /b 0
