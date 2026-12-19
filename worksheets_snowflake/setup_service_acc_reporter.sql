-- Servicekonto för streamlit, kör efter setup_roles.sql
-- klistra in publika nyckeln från rsa_key.pub

USE ROLE USERADMIN;

CREATE USER IF NOT EXISTS reporter
TYPE = SERVICE
RSA_PUBLIC_KEY = '<YOUR_PUBLIC_KEY>'
DEFAULT_ROLE = football_reader
DEFAULT_WAREHOUSE = football_wh
DEFAULT_NAMESPACE = football_db.marts
COMMENT = 'Service user for streamlit';

DESC USER reporter;

GRANT ROLE football_reader TO USER reporter;

USE ROLE SECURITYADMIN;
SHOW GRANTS TO USER reporter;