import os
import pandas as pd
import snowflake.connector
from dotenv import load_dotenv

def query_marts(query):
    # Läser inloggningen från .env i projektets rotmapp
    load_dotenv()

    with snowflake.connector.connect(
        account=os.getenv("SNOWFLAKE_ACCOUNT"),
        user=os.getenv("SNOWFLAKE_USER"),
        private_key_file=os.getenv("SNOWFLAKE_PRIVATE_KEY_PATH"),
        role=os.getenv("SNOWFLAKE_ROLE"),
        warehouse=os.getenv("SNOWFLAKE_WAREHOUSE"),
        database=os.getenv("SNOWFLAKE_DATABASE"),
        schema=os.getenv("SNOWFLAKE_SCHEMA"),
    ) as conn:
        return pd.read_sql(query, conn)