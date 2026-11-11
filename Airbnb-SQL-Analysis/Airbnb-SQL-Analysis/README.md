# 🏠 Airbnb Listings – SQL Analysis & Dashboard

End-to-end SQL project: raw Airbnb listings → data cleaning → descriptive & advanced analysis → reusable views → Power BI dashboard.

> **Data note:** `data/listings_raw.csv` is a **synthetic sample (6,110 rows)** that follows the [Inside Airbnb](http://insideairbnb.com/get-the-data/) `listings.csv` schema, with deliberately dirty rows (duplicates, zero prices, outliers, nulls). Numbers below come from running the SQL on this sample. Load a real city file into `listings_raw` to get real-world insights; no SQL changes needed.

---

## 🔑 Key Findings

| # | Finding | Evidence |
|---|---------|----------|
| 1 | **Cleaning removed 186 of 6,110 rows (3%)**: duplicates, zero/NULL prices, extreme outliers (> $10k), missing borough. | `01_create_and_clean.sql` |
| 2 | **Brooklyn has the most listings (2,243 – 37.9%)**, but **Manhattan is the priciest** (avg $165, median $130). | `02` Q2, `03` Q1 |
| 3 | **Entire homes = 52% of supply** at ~$178/night; private rooms are 40% at ~$100; hotel rooms are rare (4%) but the most expensive (~$251). | `02` Q3 |
| 4 | **Supply is concentrated in multi-listing hosts**: hosts with 2+ listings control **79.6%** of listings; just **42 "commercial" hosts (10+ listings) hold 1,723 listings (29.1%)**. | `03` Q3, `04` Q3 |
| 5 | **Brooklyn (~$72M) and Manhattan (~$67M)** lead the estimated revenue proxy (price × booked nights); Bedford-Stuyvesant is the #1 neighbourhood (~$12.1M). | `03` Q4, `04` Q1 |
| 6 | **Availability barely moves price**: average price is ~$138–$148 across all availability levels, so low availability doesn't imply a premium. | `02` Q7, `03` Q9 |
| 7 | **22.8% of listings (1,350) have 0 available days** – likely inactive or blocked calendars; a clean-up candidate for a market-size estimate. | `02` Q7 |
| 8 | **13.4% of listings require 30+ night stays**, so a sizeable slice behaves like a rental, not a short stay. | `02` Q10 |
| 9 | **808 listings (13.6%) are "top performers"** (50+ reviews and 2+ reviews/month) vs **294 (5%) underperformers** (>300 days available, <0.5 reviews/month). | `04` Q4 |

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
