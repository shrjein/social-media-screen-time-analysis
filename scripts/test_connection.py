# Checks that Python can reach the Supabase database.
# Reads DATABASE_URL from the .env file in the project folder.
import os
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine

load_dotenv()
engine = create_engine(os.getenv("DATABASE_URL"))

df = pd.read_sql("SELECT now();", engine)
print(df)
