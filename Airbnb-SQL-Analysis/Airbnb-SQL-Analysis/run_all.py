"""Builds airbnb.db: creates the raw table, loads the CSV, then runs the cleaning, analysis and view scripts.
Usage: python run_all.py   ->  then open airbnb.db in DB Browser for SQLite / sqlite3 / Power BI (ODBC)."""
import sqlite3, pandas as pd, os

DB = "airbnb.db"
if os.path.exists(DB): os.remove(DB)
con = sqlite3.connect(DB)
marker = "-- (the import step happens here; see commands above)"
create, rest = open("sql/01_create_and_clean.sql").read().split(marker)
con.executescript(create)                                            # raw table
pd.read_csv("data/listings_raw.csv").to_sql("listings_raw", con, if_exists="append", index=False)
con.executescript(rest)                                              # audit + clean table
for f in ("sql/02_basic_analysis.sql", "sql/03_advanced_analysis.sql", "sql/04_views.sql"):
    con.executescript(open(f).read())
con.commit()
print("Done:", con.execute("select count(*) from listings").fetchone()[0], "clean listings in", DB)
