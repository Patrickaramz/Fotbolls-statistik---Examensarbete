-- Warehouse, databas och scheman
USE ROLE SYSADMIN;

CREATE WAREHOUSE IF NOT EXISTS football_wh
  WITH WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Warehouse for football home advantage analytics';

CREATE DATABASE IF NOT EXISTS football_db;
CREATE SCHEMA IF NOT EXISTS football_db.staging;
CREATE SCHEMA IF NOT EXISTS football_db.warehouse;
CREATE SCHEMA IF NOT EXISTS football_db.marts;

SHOW SCHEMAS IN DATABASE football_db;
