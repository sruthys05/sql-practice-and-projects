# 🏠 Airbnb Listings – SQL Analysis & Dashboard

End-to-end SQL project: raw Airbnb listings → data cleaning → descriptive & advanced analysis → reusable views → Power BI dashboard.

> **Data note:** `data/listings_raw.csv` is a **synthetic sample (6,110 rows)** that follows the [Inside Airbnb](http://insideairbnb.com/get-the-data/) `listings.csv` schema, with deliberately dirty rows (duplicates, zero prices, outliers, nulls). Numbers below come from running the SQL on this sample. Load a real city file into `listings_raw` to get real-world insights; no SQL changes needed.

---


![Dashboard preview](dashboard/dashboard_preview.png)

---

## 📁 Project Structure

```
Airbnb-SQL-Analysis/
├── run_all.py                      # one-command build of airbnb.db
├── data/
│   ├── listings_raw.csv            # synthetic sample, Inside Airbnb schema
│   └── generate_sample_data.py     # reproduces the sample
├── sql/
│   ├── 01_create_and_clean.sql     # raw table, DQ audit, clean table
│   ├── 02_basic_analysis.sql       # 10 descriptive queries
│   ├── 03_advanced_analysis.sql    # CTEs, window functions, pivots, segmentation
│   └── 04_views.sql                # 5 reusable views for BI
├── dashboard/
│   ├── airbnb_dashboard.pbix       # <- add your Power BI file (see dashboard/README.md)
│   ├── dashboard_preview.png
│   └── README.md                   # build steps + DAX measures
├── images/                         # query result screenshots
└── README.md
```

## 🛠 SQL Skills Demonstrated

- Data cleaning: de-duplication with `ROW_NUMBER()`, `COALESCE`, `NULLIF`, `TRIM`, outlier filtering
- Feature engineering with `CASE` (price category, availability level, long-term flag)
- Aggregation, `HAVING`, subqueries, conditional aggregation (pivot)
- CTEs, `RANK`, `DENSE_RANK`, `NTILE`, running totals, median via window functions
- Views as a semantic layer for BI

## ▶️ How to Run

**SQLite (easiest) – one command**
```bash
pip install pandas
python run_all.py          # builds airbnb.db: load CSV -> clean -> analysis -> views
sqlite3 airbnb.db "SELECT * FROM v_borough_summary;"
```
Or run the scripts manually in a SQL client in order `01 → 02 → 03 → 04` (import `data/listings_raw.csv` into `listings_raw` after the `CREATE TABLE` in script 01).

**PostgreSQL / MySQL:** replace the import with `\copy listings_raw FROM 'data/listings_raw.csv' CSV HEADER` (Postgres) or `LOAD DATA INFILE` (MySQL). Everything else is standard SQL (`CREATE TABLE AS`, window functions need Postgres or MySQL 8+).

## 🖼 Query Result Screenshots

| | |
|---|---|
| ![](images/02_q02_listings_and_average_price_by_borough.png) | ![](images/02_q03_room_type_distribution_and_pricing.png) |
| ![](images/03_q01_median_vs_average_price_by_borough_media.png) | ![](images/03_q03_host_concentration_do_a_few_hosts_own_mo.png) |

All screenshots are in [`images/`](images/).

## 🔮 Next Steps
- Swap in a real Inside Airbnb city + `calendar.csv` for true occupancy and price seasonality
- Add a host-level cohort analysis and review sentiment
- Schedule the SQL as a pipeline (dbt / Airflow)
