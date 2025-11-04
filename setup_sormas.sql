-- ==========================
-- SORMAS DB SETUP (Portable)
-- ==========================

-- Connect as superuser
\c postgres

-- Terminate active sessions to allow DROP DATABASE
DO
$$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT pid FROM pg_stat_activity WHERE datname IN ('sormas', 'sormas_audit'))
    LOOP
        EXECUTE 'SELECT pg_terminate_backend(' || r.pid || ');';
    END LOOP;
END
$$;

-- Clean slate (databases first, then user)
DROP DATABASE IF EXISTS sormas;
DROP DATABASE IF EXISTS sormas_audit;
DROP USER IF EXISTS sormas_user;

-- Required for Liquibase
ALTER SYSTEM SET max_prepared_transactions = 64;
SELECT pg_reload_conf();

-- Create user
CREATE USER sormas_user WITH PASSWORD '12345' CREATEDB;

-- Create main DB
CREATE DATABASE sormas OWNER sormas_user ENCODING 'UTF8' TEMPLATE template0;

-- Create audit DB
CREATE DATABASE sormas_audit OWNER sormas_user ENCODING 'UTF8' TEMPLATE template0;

-- Connect to main DB
\c sormas

-- Required extension
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS unaccent;

-- Fix ownership and privileges
ALTER SCHEMA public OWNER TO sormas_user;
GRANT ALL ON SCHEMA public TO sormas_user;

-- Default privileges for future objects
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO sormas_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO sormas_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON FUNCTIONS TO sormas_user;
