-- =====================================================================
-- 04_views.sql  |  Reusable views that feed the Power BI dashboard
-- =====================================================================

DROP VIEW IF EXISTS v_borough_summary;
CREATE VIEW v_borough_summary AS
SELECT neighbourhood_group AS borough,
       COUNT(*)                                   AS listings,
       COUNT(DISTINCT host_id)                    AS hosts,
       ROUND(AVG(price), 2)                       AS avg_price,
       ROUND(AVG(availability_365), 1)            AS avg_availability,
       ROUND(SUM(price * (365 - availability_365)) / 1000000.0, 2) AS est_revenue_millions
FROM listings
GROUP BY neighbourhood_group;

DROP VIEW IF EXISTS v_room_type_performance;
CREATE VIEW v_room_type_performance AS
SELECT room_type,
       COUNT(*)                         AS listings,
       ROUND(AVG(price), 2)             AS avg_price,
       ROUND(AVG(reviews_per_month), 2) AS avg_reviews_per_month,
       ROUND(AVG(availability_365), 1)  AS avg_availability
FROM listings
GROUP BY room_type;

DROP VIEW IF EXISTS v_neighbourhood_ranking;
CREATE VIEW v_neighbourhood_ranking AS
SELECT neighbourhood_group AS borough, neighbourhood,
       COUNT(*)                         AS listings,
       ROUND(AVG(price), 2)             AS avg_price,
       RANK() OVER (ORDER BY AVG(price) DESC) AS price_rank,
       RANK() OVER (ORDER BY COUNT(*) DESC)   AS volume_rank
FROM listings
GROUP BY neighbourhood_group, neighbourhood
HAVING COUNT(*) >= 15;

DROP VIEW IF EXISTS v_host_summary;
CREATE VIEW v_host_summary AS
SELECT host_id, host_name,
       COUNT(*)                         AS listings,
       ROUND(AVG(price), 2)             AS avg_price,
       SUM(number_of_reviews)           AS total_reviews,
       CASE WHEN COUNT(*) >= 10 THEN 'Commercial (10+)'
            WHEN COUNT(*) >= 2  THEN 'Multi-listing (2-9)'
            ELSE 'Single listing' END   AS host_type
FROM listings
GROUP BY host_id, host_name;

DROP VIEW IF EXISTS v_listing_quality;
CREATE VIEW v_listing_quality AS
SELECT id, name, neighbourhood_group AS borough, room_type, price,
       number_of_reviews, reviews_per_month, availability_365,
       CASE WHEN number_of_reviews >= 50 AND reviews_per_month >= 2 THEN 'Top performer'
            WHEN number_of_reviews = 0                              THEN 'No reviews yet'
            WHEN availability_365 > 300 AND reviews_per_month < 0.5 THEN 'Underperforming'
            ELSE 'Average' END AS performance_tier
FROM listings;

-- Q1: Borough summary view
SELECT * FROM v_borough_summary ORDER BY est_revenue_millions DESC;

-- Q2: Room type performance view
SELECT * FROM v_room_type_performance ORDER BY listings DESC;

-- Q3: Host type mix from v_host_summary
SELECT host_type, COUNT(*) AS hosts, SUM(listings) AS listings, ROUND(AVG(avg_price), 2) AS avg_price
FROM v_host_summary
GROUP BY host_type
ORDER BY hosts DESC;

-- Q4: Listing performance tiers
SELECT performance_tier, COUNT(*) AS listings, ROUND(AVG(price), 2) AS avg_price
FROM v_listing_quality
GROUP BY performance_tier
ORDER BY listings DESC;

-- Q5: Top 5 neighbourhoods by price rank
SELECT borough, neighbourhood, listings, avg_price, price_rank
FROM v_neighbourhood_ranking
ORDER BY price_rank
LIMIT 5;
