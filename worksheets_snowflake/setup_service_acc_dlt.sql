USE ROLE USERADMIN;

CREATE USER IF NOT EXISTS football_extract_loader
  TYPE = SERVICE
  RSA_PUBLIC_KEY = '<YOUR_PUBLIC_KEY_STRING_HERE>'
  DEFAULT_ROLE = football_dlt_writer
  DEFAULT_WAREHOUSE = football_wh
  DEFAULT_NAMESPACE = football_db.staging
  COMMENT = 'Service user for dlt pipeline';

DESC USER football_extract_loader;

-- Ge servicekontot dlt rollen
GRANT ROLE football_dlt_writer TO USER football_extract_loader;

-- Kolla att allt blev rätt
USE ROLE SECURITYADMIN;
SHOW GRANTS TO USER football_extract_loader;

USE ROLE SECURITYADMIN;
GRANT CREATE SCHEMA ON DATABASE football_db TO ROLE football_dlt_writer;