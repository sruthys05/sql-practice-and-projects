-- =====================================================================
-- 02_basic_analysis.sql  |  Descriptive analysis on the clean table
-- =====================================================================

-- Q1: Market overview (KPIs)
SELECT COUNT(*)                         AS total_listings,
       COUNT(DISTINCT host_id)          AS total_hosts,
       ROUND(AVG(price), 2)             AS avg_price,
       MIN(price)                       AS min_price,
       MAX(price)                       AS max_price,
       ROUND(AVG(availability_365), 1)  AS avg_availability_days
FROM listings;

-- Q2: Listings and average price by borough
SELECT neighbourhood_group AS borough,
       COUNT(*)                         AS listings,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM listings), 1) AS pct_of_total,
       ROUND(AVG(price), 2)             AS avg_price
FROM listings
GROUP BY neighbourhood_group
ORDER BY listings DESC;

-- Q3: Room type distribution and pricing
SELECT room_type,
       COUNT(*)                         AS listings,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM listings), 1) AS pct_of_total,
       ROUND(AVG(price), 2)             AS avg_price
FROM listings
GROUP BY room_type
ORDER BY listings DESC;

-- Q4: Top 10 most expensive neighbourhoods (min 20 listings)
SELECT neighbourhood_group AS borough, neighbourhood,
       COUNT(*)                         AS listings,
       ROUND(AVG(price), 2)             AS avg_price
FROM listings
GROUP BY neighbourhood_group, neighbourhood
HAVING COUNT(*) >= 20
ORDER BY avg_price DESC
LIMIT 10;

-- Q5: Top 10 neighbourhoods by number of listings
SELECT neighbourhood_group AS borough, neighbourhood,
       COUNT(*)                         AS listings,
       ROUND(AVG(price), 2)             AS avg_price
FROM listings
GROUP BY neighbourhood_group, neighbourhood
ORDER BY listings DESC
LIMIT 10;

-- Q6: Price category mix
SELECT price_category,
       COUNT(*)                         AS listings,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM listings), 1) AS pct_of_total
FROM listings
GROUP BY price_category
ORDER BY MIN(price);

-- Q7: Availability level distribution
SELECT availability_level,
       COUNT(*)                         AS listings,
       ROUND(AVG(price), 2)             AS avg_price,
       ROUND(AVG(number_of_reviews), 1) AS avg_reviews
FROM listings
GROUP BY availability_level
ORDER BY listings DESC;

-- Q8: Hosts with the most listings (top 10)
SELECT host_id, host_name,
       COUNT(*)                         AS listings,
       ROUND(AVG(price), 2)             AS avg_price
FROM listings
GROUP BY host_id, host_name
ORDER BY listings DESC
LIMIT 10;

-- Q9: Most reviewed listings (top 10)
SELECT id, name, neighbourhood_group AS borough, room_type, price, number_of_reviews
FROM listings
ORDER BY number_of_reviews DESC
LIMIT 10;

-- Q10: Short-term vs long-term minimum stay
SELECT CASE WHEN is_long_term = 1 THEN 'Long-term (30+ nights)' ELSE 'Short-term (<30 nights)' END AS stay_type,
       COUNT(*)                         AS listings,
       ROUND(AVG(price), 2)             AS avg_price
FROM listings
GROUP BY is_long_term;
