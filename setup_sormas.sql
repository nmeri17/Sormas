DROP DATABASE IF EXISTS sormas;
DROP USER IF EXISTS sormas_user;
CREATE USER sormas_user WITH PASSWORD '12345' CREATEDB;
CREATE DATABASE sormas WITH OWNER = sormas_user ENCODING = 'UTF8';
\connect sormas;
CREATE OR REPLACE PROCEDURAL LANGUAGE plpgsql;
ALTER PROCEDURAL LANGUAGE plpgsql OWNER TO sormas_user;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS unaccent;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO sormas_user;
-- ADD THIS: Enable prepared transactions for Liquibase migrations (fixes rollback)
ALTER SYSTEM SET max_prepared_transactions = 64;
SELECT pg_reload_conf();
