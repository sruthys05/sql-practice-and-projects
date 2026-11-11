-- =====================================================================
-- 01_create_and_clean.sql
-- Purpose : Create the raw table, audit data quality, build a clean table
-- Dialect : SQLite (ANSI-friendly; PostgreSQL notes inline)
-- =====================================================================

-- ---------------------------------------------------------------------
-- STEP 1: Raw table (load data/listings_raw.csv into it)
--   SQLite CLI : .mode csv  /  .import --skip 1 data/listings_raw.csv listings_raw
--   PostgreSQL : \copy listings_raw FROM 'data/listings_raw.csv' CSV HEADER
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS listings_raw;
CREATE TABLE listings_raw (
    id                              INTEGER,
    name                            TEXT,
    host_id                         INTEGER,
    host_name                       TEXT,
    neighbourhood_group             TEXT,
    neighbourhood                   TEXT,
    latitude                        REAL,
    longitude                       REAL,
    room_type                       TEXT,
    price                           REAL,
    minimum_nights                  INTEGER,
    number_of_reviews               INTEGER,
    last_review                     TEXT,
    reviews_per_month               REAL,
    calculated_host_listings_count  INTEGER,
    availability_365                INTEGER
);

-- (the import step happens here; see commands above)

-- ---------------------------------------------------------------------
-- STEP 2: Data-quality audit on the raw data
-- ---------------------------------------------------------------------
SELECT
    COUNT(*)                                             AS total_rows,
    COUNT(DISTINCT id)                                   AS distinct_ids,
    COUNT(*) - COUNT(DISTINCT id)                        AS duplicate_rows,
    SUM(CASE WHEN price IS NULL OR price <= 0 THEN 1 ELSE 0 END)  AS bad_price_rows,
    SUM(CASE WHEN price > 10000 THEN 1 ELSE 0 END)       AS price_outliers,
    SUM(CASE WHEN name IS NULL OR TRIM(name) = '' THEN 1 ELSE 0 END) AS missing_names,
    SUM(CASE WHEN reviews_per_month IS NULL THEN 1 ELSE 0 END)       AS null_reviews_per_month,
    SUM(CASE WHEN neighbourhood_group IS NULL THEN 1 ELSE 0 END)     AS missing_borough
FROM listings_raw;

-- ---------------------------------------------------------------------
-- STEP 3: Clean table
--   * de-duplicate on id (keep latest review)
--   * drop zero/NULL price and extreme outliers (> 10,000)
--   * trim text, label unnamed listings
--   * NULL reviews_per_month -> 0 (no reviews = 0 reviews/month)
--   * derive price_category, availability_level, is_long_term
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS listings;
CREATE TABLE listings AS
SELECT
    id,
    COALESCE(NULLIF(TRIM(name), ''), 'Unnamed listing')   AS name,
    host_id,
    TRIM(host_name)                                       AS host_name,
    TRIM(neighbourhood_group)                             AS neighbourhood_group,
    TRIM(neighbourhood)                                   AS neighbourhood,
    latitude,
    longitude,
    TRIM(room_type)                                       AS room_type,
    price,
    minimum_nights,
    number_of_reviews,
    last_review,
    COALESCE(reviews_per_month, 0)                        AS reviews_per_month,
    calculated_host_listings_count,
    availability_365,
    CASE WHEN price < 75  THEN 'Budget'
         WHEN price < 150 THEN 'Mid-range'
         WHEN price < 300 THEN 'Upscale'
         ELSE 'Luxury' END                                AS price_category,
    CASE WHEN availability_365 = 0   THEN 'Unavailable'
         WHEN availability_365 <= 90 THEN 'Low'
         WHEN availability_365 <= 250 THEN 'Medium'
         ELSE 'High' END                                  AS availability_level,
    CASE WHEN minimum_nights >= 30 THEN 1 ELSE 0 END      AS is_long_term
FROM (
    SELECT r.*,
           ROW_NUMBER() OVER (PARTITION BY id ORDER BY last_review DESC) AS rn
    FROM listings_raw r
) t
WHERE rn = 1
  AND price > 0
  AND price <= 10000
  AND neighbourhood_group IS NOT NULL;

CREATE INDEX idx_listings_borough ON listings (neighbourhood_group);
CREATE INDEX idx_listings_host    ON listings (host_id);
CREATE INDEX idx_listings_room    ON listings (room_type);

-- ---------------------------------------------------------------------
-- STEP 4: Verify cleaning
-- ---------------------------------------------------------------------
SELECT (SELECT COUNT(*) FROM listings_raw) AS raw_rows,
       (SELECT COUNT(*) FROM listings)     AS clean_rows,
       (SELECT COUNT(*) FROM listings_raw) - (SELECT COUNT(*) FROM listings) AS rows_removed;
