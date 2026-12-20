-- servicekonto för dbt, kör efter setup_roles.sql
-- klistra in publika nyckeln från rsa_key.pub (utan BEGIN/END-raderna)

USE ROLE USERADMIN;

CREATE USER IF NOT EXISTS football_transformer
  TYPE = SERVICE
  RSA_PUBLIC_KEY = '<YOUR_PUBLIC_KEY_STRING_HERE>'
  DEFAULT_ROLE = football_dbt_transformer
  DEFAULT_WAREHOUSE = football_wh
  DEFAULT_NAMESPACE = football_db.warehouse
  COMMENT = 'Service user for dbt';

DESC USER football_transformer;

GRANT ROLE football_dbt_transformer TO USER football_transformer;

USE ROLE SECURITYADMIN;
SHOW GRANTS TO USER football_transformer;
