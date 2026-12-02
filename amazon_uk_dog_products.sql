-- ==============================================================
-- Amazon UK Dog Products: Market Analysis in SQL
-- Author: Bianca-Ioana Lacatusu
-- Source: Amazon UK Products Dataset 2023 by asaniczka (Kaggle),
--         licence ODC-By v1.0, filtered in Power Query
--         to 5,012 dog products
-- Database: PostgreSQL 16
-- ==============================================================

-- 1. Create the table (run once)
CREATE TABLE dog_products (
    asin                 TEXT PRIMARY KEY,
    title                TEXT,
    stars                NUMERIC(2,1),
    reviews              INTEGER,
    price                NUMERIC(10,2),
    is_best_seller       TEXT,
    bought_in_last_month INTEGER,
    product_type         TEXT
);
-- Then import dog_products.csv into this table
-- (pgAdmin: right-click the table > Import/Export Data > CSV, header on, encoding UTF8)

-- 2. Check the import: should return 5,012 rows
SELECT COUNT(*) FROM dog_products;

-- 3. Products per type: should match metrics_by_type in Excel
SELECT product_type, COUNT(*) AS products
FROM dog_products
GROUP BY product_type
ORDER BY products DESC;

-- 4. Overall median price and share of products priced £20-35
SELECT
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price)::numeric, 2) AS median_price,
    ROUND(AVG(CASE WHEN price BETWEEN 20 AND 35 THEN 1 ELSE 0 END) * 100, 1) AS pct_20_35
FROM dog_products;

-- 5. Metrics by product type (same as metrics_by_type in Excel)
SELECT
    product_type,
    COUNT(*) AS products,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price)::numeric, 2) AS median_price,
    ROUND(AVG(CASE WHEN price BETWEEN 20 AND 35 THEN 1 ELSE 0 END) * 100, 1) AS pct_20_35,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY reviews) AS median_reviews,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY bought_in_last_month) AS median_bought
FROM dog_products
GROUP BY product_type
ORDER BY products DESC;

-- 6. Investigate the 'bark' rule: which Training aids are not anti-bark devices?
SELECT asin, title, price
FROM dog_products
WHERE product_type = 'Training aids'
  AND title ILIKE '%bark%'
ORDER BY title;

-- 7. Preview the fix: Training aids that mention 'bark' but are not training devices
--    (brand names such as Barking Heads, calming treats that list barking as a symptom)
SELECT asin, title, price
FROM dog_products
WHERE product_type = 'Training aids'
  AND title ILIKE '%bark%'
  AND NOT (title ILIKE '%collar%' OR title ILIKE '%device%'
        OR title ILIKE '%deterr%' OR title ILIKE '%ultrasonic%'
        OR title ILIKE '%whistle%' OR title ILIKE '%muzzle%'
        OR title ILIKE '%clicker%' OR title ILIKE '%trainer%'
        OR title ILIKE '%spray%' OR title ILIKE '%corrector%')
ORDER BY title;

-- 8. Apply the fix: move these 28 products to their correct type (run once)
UPDATE dog_products
SET product_type = CASE
        WHEN title ILIKE '%cough%' OR title ILIKE '%camera%' THEN 'Other'
        WHEN title ILIKE '%walking bag%' THEN 'Walking gear'
        WHEN title ILIKE '%tree bark%'
          OR (title ILIKE '%calming%' AND title ILIKE '%tablet%'
              AND title NOT ILIKE '%treat%') THEN 'Supplements'
        WHEN title ILIKE '%treat%' OR title ILIKE '%chew%'
          OR title ILIKE '%cake%' THEN 'Treats & chews'
        WHEN title ILIKE '%barking heads%' OR title ILIKE '%food%' THEN 'Food'
        ELSE 'Other'
    END
WHERE product_type = 'Training aids'
  AND title ILIKE '%bark%'
  AND NOT (title ILIKE '%collar%' OR title ILIKE '%device%'
        OR title ILIKE '%deterr%' OR title ILIKE '%ultrasonic%'
        OR title ILIKE '%whistle%' OR title ILIKE '%muzzle%'
        OR title ILIKE '%clicker%' OR title ILIKE '%trainer%'
        OR title ILIKE '%spray%' OR title ILIKE '%corrector%');

-- 9. Product types with at least 100 products and at least 25% priced £20-35
--    (WHERE filters rows before grouping; HAVING filters groups after grouping)
SELECT
    product_type,
    COUNT(*) AS products,
    ROUND(AVG(CASE WHEN price BETWEEN 20 AND 35 THEN 1 ELSE 0 END) * 100, 1) AS pct_20_35
FROM dog_products
GROUP BY product_type
HAVING COUNT(*) >= 100
   AND AVG(CASE WHEN price BETWEEN 20 AND 35 THEN 1 ELSE 0 END) >= 0.25
ORDER BY pct_20_35 DESC;

-- 10a. Store the shortlist from finding 5 in a small lookup table (run once)
CREATE TABLE shortlist (
    product_type TEXT PRIMARY KEY,
    reason       TEXT
);
INSERT INTO shortlist (product_type, reason) VALUES
    ('Walking gear',   'Light accessory: check premium versions and bundles'),
    ('Grooming',       'Light accessory: check premium versions and bundles'),
    ('Beds & bedding', 'Only light blankets and cushions');

-- 10b. INNER JOIN: only the shortlisted types, with their products priced £20-35
SELECT s.product_type, s.reason, COUNT(*) AS products_20_35
FROM dog_products AS d
JOIN shortlist AS s ON s.product_type = d.product_type
WHERE d.price BETWEEN 20 AND 35
GROUP BY s.product_type, s.reason
ORDER BY products_20_35 DESC;

-- 10c. LEFT JOIN: every product type, with the shortlist reason where there is one
SELECT d.product_type, COUNT(*) AS products,
       COALESCE(s.reason, 'Not shortlisted') AS shortlist_reason
FROM dog_products AS d
LEFT JOIN shortlist AS s ON s.product_type = d.product_type
GROUP BY d.product_type, s.reason
ORDER BY products DESC;

-- 11. Top 3 best-selling products priced £20-35 in each shortlisted type
--     (CTE + window function: ROW_NUMBER restarts at 1 for each product type)
WITH ranked AS (
    SELECT
        d.product_type,
        d.title,
        d.price,
        d.bought_in_last_month,
        d.reviews,
        ROW_NUMBER() OVER (
            PARTITION BY d.product_type
            ORDER BY d.bought_in_last_month DESC, d.reviews DESC
        ) AS rank_in_type
    FROM dog_products AS d
    JOIN shortlist AS s ON s.product_type = d.product_type
    WHERE d.price BETWEEN 20 AND 35
)
SELECT product_type, rank_in_type, price, bought_in_last_month, reviews, title
FROM ranked
WHERE rank_in_type <= 3
ORDER BY product_type, rank_in_type;
