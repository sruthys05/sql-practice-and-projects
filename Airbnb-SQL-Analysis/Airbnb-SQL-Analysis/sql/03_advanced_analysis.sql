-- =====================================================================
-- 03_advanced_analysis.sql  |  CTEs, window functions, segmentation
-- =====================================================================

-- Q1: Median vs average price by borough (median resists outliers)
WITH ranked AS (
    SELECT neighbourhood_group, price,
           ROW_NUMBER() OVER (PARTITION BY neighbourhood_group ORDER BY price) AS rn,
           COUNT(*)     OVER (PARTITION BY neighbourhood_group)                AS cnt
    FROM listings
)
SELECT neighbourhood_group AS borough,
       ROUND(AVG(price), 2) AS median_price,
       (SELECT ROUND(AVG(price), 2) FROM listings l WHERE l.neighbourhood_group = ranked.neighbourhood_group) AS avg_price
FROM ranked
WHERE rn IN ((cnt + 1) / 2, (cnt + 2) / 2)
GROUP BY neighbourhood_group
ORDER BY median_price DESC;

-- Q2: Top 3 most expensive neighbourhoods inside each borough (RANK)
WITH nb AS (
    SELECT neighbourhood_group AS borough, neighbourhood,
           COUNT(*) AS listings, ROUND(AVG(price), 2) AS avg_price
    FROM listings
    GROUP BY neighbourhood_group, neighbourhood
    HAVING COUNT(*) >= 15
), ranked AS (
    SELECT *, RANK() OVER (PARTITION BY borough ORDER BY avg_price DESC) AS price_rank
    FROM nb
)
SELECT borough, price_rank, neighbourhood, listings, avg_price
FROM ranked
WHERE price_rank <= 3
ORDER BY borough, price_rank;

-- Q3: Host concentration - do a few hosts own most listings?
WITH host_counts AS (
    SELECT host_id, COUNT(*) AS listings FROM listings GROUP BY host_id
), bucketed AS (
    SELECT CASE WHEN listings = 1 THEN '1 listing'
                WHEN listings BETWEEN 2 AND 4 THEN '2-4 listings'
                WHEN listings BETWEEN 5 AND 9 THEN '5-9 listings'
                ELSE '10+ listings' END AS host_segment,
           listings
    FROM host_counts
)
SELECT host_segment,
       COUNT(*)                                   AS hosts,
       SUM(listings)                              AS listings,
       ROUND(100.0 * SUM(listings) / (SELECT SUM(listings) FROM host_counts), 1) AS pct_of_listings
FROM bucketed
GROUP BY host_segment
ORDER BY MIN(listings);

-- Q4: Estimated annual revenue proxy = price x booked nights (365 - availability)
SELECT neighbourhood_group AS borough, neighbourhood,
       COUNT(*)                                          AS listings,
       ROUND(SUM(price * (365 - availability_365)) / 1000000.0, 2) AS est_revenue_millions,
       ROUND(AVG(365 - availability_365), 0)             AS avg_booked_nights
FROM listings
GROUP BY neighbourhood_group, neighbourhood
ORDER BY est_revenue_millions DESC
LIMIT 10;

-- Q5: Price quartiles with NTILE
WITH q AS (
    SELECT *, NTILE(4) OVER (ORDER BY price) AS price_quartile FROM listings
)
SELECT price_quartile,
       MIN(price) AS min_price, MAX(price) AS max_price,
       ROUND(AVG(reviews_per_month), 2)  AS avg_reviews_per_month,
       ROUND(AVG(availability_365), 0)   AS avg_availability
FROM q
GROUP BY price_quartile
ORDER BY price_quartile;

-- Q6: Listings priced far above their neighbourhood norm (> 2x avg)
WITH nb_avg AS (
    SELECT neighbourhood, AVG(price) AS nb_avg_price FROM listings GROUP BY neighbourhood
)
SELECT l.id, l.name, l.neighbourhood, l.room_type, l.price,
       ROUND(n.nb_avg_price, 2)           AS neighbourhood_avg,
       ROUND(l.price / n.nb_avg_price, 2) AS price_ratio
FROM listings l
JOIN nb_avg n ON n.neighbourhood = l.neighbourhood
WHERE l.price > 2 * n.nb_avg_price AND l.number_of_reviews >= 10
ORDER BY price_ratio DESC
LIMIT 10;

-- Q7: Cumulative share of listings by neighbourhood (Pareto view)
WITH nb AS (
    SELECT neighbourhood, COUNT(*) AS listings FROM listings GROUP BY neighbourhood
), cum AS (
    SELECT neighbourhood, listings,
           SUM(listings) OVER (ORDER BY listings DESC, neighbourhood) AS running_total
    FROM nb
)
SELECT neighbourhood, listings,
       ROUND(100.0 * running_total / (SELECT COUNT(*) FROM listings), 1) AS cumulative_pct
FROM cum
ORDER BY listings DESC, neighbourhood
LIMIT 10;

-- Q8: Borough x room type price matrix (conditional aggregation / pivot)
SELECT neighbourhood_group AS borough,
       ROUND(AVG(CASE WHEN room_type = 'Entire home/apt' THEN price END), 0) AS entire_home,
       ROUND(AVG(CASE WHEN room_type = 'Private room'    THEN price END), 0) AS private_room,
       ROUND(AVG(CASE WHEN room_type = 'Shared room'     THEN price END), 0) AS shared_room,
       ROUND(AVG(CASE WHEN room_type = 'Hotel room'      THEN price END), 0) AS hotel_room
FROM listings
GROUP BY neighbourhood_group
ORDER BY entire_home DESC;

-- Q9: Availability vs price and review activity
SELECT availability_level,
       COUNT(*)                         AS listings,
       ROUND(AVG(price), 2)             AS avg_price,
       ROUND(AVG(reviews_per_month), 2) AS avg_reviews_per_month
FROM listings
WHERE availability_level <> 'Unavailable'
GROUP BY availability_level
ORDER BY avg_reviews_per_month DESC;

-- Q10: Top 10 high-performing listings (50+ reviews, 2+ reviews/month)
SELECT id, name, neighbourhood_group AS borough, room_type, price,
       number_of_reviews, reviews_per_month,
       DENSE_RANK() OVER (ORDER BY number_of_reviews DESC) AS review_rank
FROM listings
WHERE number_of_reviews >= 50 AND reviews_per_month >= 2
ORDER BY review_rank
LIMIT 10;
