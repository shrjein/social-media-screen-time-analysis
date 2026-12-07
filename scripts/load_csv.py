# Loads the local copy of the Kaggle CSV into a pandas DataFrame.
import pandas as pd
from pathlib import Path

file_path = Path(__file__).parent.parent / "data" / "social_media_screentime_mental_health_2026.csv"

df = pd.read_csv(file_path)

print(df.shape)
print(df.head())
