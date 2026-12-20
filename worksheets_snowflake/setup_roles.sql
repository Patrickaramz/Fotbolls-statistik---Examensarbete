-- Roller
USE ROLE USERADMIN;

CREATE ROLE IF NOT EXISTS football_reader
  COMMENT = 'Read access to marts for Streamlit';

CREATE ROLE IF NOT EXISTS football_dlt_writer
  COMMENT = 'Write access to staging for dlt ingestion';

CREATE ROLE IF NOT EXISTS football_dbt_transformer
  COMMENT = 'Read staging and build models in warehouse and marts via dbt';

-- Rättigheter
USE ROLE SECURITYADMIN;

GRANT USAGE ON WAREHOUSE football_wh TO ROLE football_reader;
GRANT USAGE ON WAREHOUSE football_wh TO ROLE football_dlt_writer;
GRANT USAGE ON WAREHOUSE football_wh TO ROLE football_dbt_transformer;

GRANT USAGE ON DATABASE football_db TO ROLE football_reader;
GRANT USAGE ON DATABASE football_db TO ROLE football_dlt_writer;
GRANT USAGE ON DATABASE football_db TO ROLE football_dbt_transformer;

-- football_reader: läser marts
GRANT USAGE ON SCHEMA football_db.marts TO ROLE football_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA football_db.marts TO ROLE football_reader;
GRANT SELECT ON FUTURE TABLES IN SCHEMA football_db.marts TO ROLE football_reader;
GRANT SELECT ON ALL VIEWS IN SCHEMA football_db.marts TO ROLE football_reader;
GRANT SELECT ON FUTURE VIEWS IN SCHEMA football_db.marts TO ROLE football_reader;

-- football_dlt_writer: laddar till staging
GRANT USAGE ON SCHEMA football_db.staging TO ROLE football_dlt_writer;
GRANT CREATE TABLE, CREATE STAGE, CREATE FILE FORMAT ON SCHEMA football_db.staging TO ROLE football_dlt_writer;
GRANT INSERT, UPDATE, DELETE, SELECT ON ALL TABLES IN SCHEMA football_db.staging TO ROLE football_dlt_writer;
GRANT INSERT, UPDATE, DELETE, SELECT ON FUTURE TABLES IN SCHEMA football_db.staging TO ROLE football_dlt_writer;
-- dlt merge laddar först till ett eget schema (staging_staging) och behöver därför skapa scheman
GRANT CREATE SCHEMA ON DATABASE football_db TO ROLE football_dlt_writer;

-- football_dbt_transformer: läser staging, bygger warehouse och marts
GRANT USAGE ON SCHEMA football_db.staging TO ROLE football_dbt_transformer;
GRANT SELECT ON ALL TABLES IN SCHEMA football_db.staging TO ROLE football_dbt_transformer;
GRANT SELECT ON FUTURE TABLES IN SCHEMA football_db.staging TO ROLE football_dbt_transformer;

GRANT USAGE ON SCHEMA football_db.warehouse TO ROLE football_dbt_transformer;
GRANT CREATE TABLE, CREATE VIEW ON SCHEMA football_db.warehouse TO ROLE football_dbt_transformer;
GRANT INSERT, UPDATE, DELETE, SELECT ON ALL TABLES IN SCHEMA football_db.warehouse TO ROLE football_dbt_transformer;
GRANT INSERT, UPDATE, DELETE, SELECT ON FUTURE TABLES IN SCHEMA football_db.warehouse TO ROLE football_dbt_transformer;

GRANT USAGE ON SCHEMA football_db.marts TO ROLE football_dbt_transformer;
GRANT CREATE TABLE, CREATE VIEW ON SCHEMA football_db.marts TO ROLE football_dbt_transformer;
GRANT INSERT, UPDATE, DELETE, SELECT ON ALL TABLES IN SCHEMA football_db.marts TO ROLE football_dbt_transformer;
GRANT INSERT, UPDATE, DELETE, SELECT ON FUTURE TABLES IN SCHEMA football_db.marts TO ROLE football_dbt_transformer;

GRANT ROLE football_reader TO ROLE SYSADMIN;
GRANT ROLE football_dlt_writer TO ROLE SYSADMIN;
GRANT ROLE football_dbt_transformer TO ROLE SYSADMIN;

-- Ge mitt eget konto rollerna
USE ROLE USERADMIN;
GRANT ROLE football_dlt_writer TO USER "payye.karamz";
GRANT ROLE football_dbt_transformer TO USER "payye.karamz";
GRANT ROLE football_reader TO USER "payye.karamz";

-- Kolla att allt blev rätt
USE ROLE SECURITYADMIN;
SHOW GRANTS TO ROLE football_reader;
SHOW GRANTS TO ROLE football_dlt_writer;
SHOW GRANTS TO ROLE football_dbt_transformer;
SHOW FUTURE GRANTS IN SCHEMA football_db.marts;
SHOW GRANTS TO USER "payye.karamz";
