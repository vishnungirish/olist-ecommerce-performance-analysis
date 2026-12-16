-- =====================================================
-- OLIST E-COMMERCE CAPSTONE
-- 04. DATA CLEANING
-- =====================================================

-- 4.1 Product data cleaning

-- A. Complete missing product category translations

CREATE OR REPLACE VIEW vw_category_translation_clean AS

SELECT
    product_category_name,
    product_category_name_english
FROM category_translation

UNION ALL

SELECT
    'pc_gamer',
    'gaming_pc'

UNION ALL

SELECT
    'portateis_cozinha_e_preparadores_de_alimentos',
    'kitchen_appliances_and_food_preparation';
    
    -- B. Clean product data and integrate category translations

CREATE OR REPLACE VIEW vw_products_clean AS

SELECT
    p.product_id,
    p.product_category_name,

    COALESCE(
        t.product_category_name_english,
        'unknown'
    ) AS product_category_name_english,

    p.product_name_lenght,
    p.product_description_lenght,
    p.product_photos_qty,

    NULLIF(p.product_weight_g, 0) AS product_weight_g,

    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm

FROM products p

LEFT JOIN vw_category_translation_clean t
    ON p.product_category_name = t.product_category_name;
    
    -- C. Verify product data cleaning

-- Check category translation count

SELECT COUNT(*) AS total_category_translations
FROM vw_category_translation_clean;


-- Compare original and cleaned product counts

SELECT
    (SELECT COUNT(*) FROM products) AS original_products,
    (SELECT COUNT(*) FROM vw_products_clean) AS cleaned_products;


-- Check remaining missing categories and weights

SELECT
    SUM(product_category_name_english = 'unknown')
        AS unknown_categories,

    SUM(product_weight_g = 0)
        AS zero_weight_products,

    SUM(product_weight_g IS NULL)
        AS missing_weight_products

FROM vw_products_clean;

-- =====================================================
-- 4.2 Geolocation data cleaning
-- =====================================================

-- A. Standardise and deduplicate geolocation records

CREATE OR REPLACE VIEW vw_geolocation_clean AS

SELECT DISTINCT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    LOWER(TRIM(geolocation_city)) AS geolocation_city,
    UPPER(TRIM(geolocation_state)) AS geolocation_state,

    CASE
        WHEN geolocation_lat BETWEEN -34 AND 6
         AND geolocation_lng BETWEEN -74 AND -34
        THEN 1
        ELSE 0
    END AS valid_coordinates

FROM geolocation;

-- B. Create one geographical record per ZIP code prefix

CREATE OR REPLACE VIEW vw_geolocation_zip_lookup AS

SELECT
    geolocation_zip_code_prefix,

    AVG(geolocation_lat) AS latitude,
    AVG(geolocation_lng) AS longitude

FROM vw_geolocation_clean

WHERE valid_coordinates = 1

GROUP BY geolocation_zip_code_prefix;

-- C. Verify geolocation cleaning

SELECT
    (SELECT COUNT(*) FROM geolocation)
        AS original_geo_rows,

    (SELECT COUNT(*) FROM vw_geolocation_clean)
        AS cleaned_geo_rows,

    (SELECT COUNT(*) FROM geolocation)
    -
    (SELECT COUNT(*) FROM vw_geolocation_clean)
        AS rows_removed;


-- Check geographical outliers

SELECT
    valid_coordinates,
    COUNT(*) AS total_records
FROM vw_geolocation_clean
GROUP BY valid_coordinates;


-- Verify ZIP code lookup uniqueness

SELECT
    COUNT(*) AS lookup_rows,

    COUNT(DISTINCT geolocation_zip_code_prefix)
        AS unique_zip_codes,

    COUNT(*) -
    COUNT(DISTINCT geolocation_zip_code_prefix)
        AS duplicate_zip_codes

FROM vw_geolocation_zip_lookup;


-- Verify whitespace cleaning

SELECT
    SUM(
        CHAR_LENGTH(geolocation_city) <>
        CHAR_LENGTH(TRIM(geolocation_city))
    ) AS whitespace_rows

FROM vw_geolocation_clean;

-- =====================================================
-- 4.3 Final data cleaning verification
-- =====================================================

-- A. Verify coordinate validity

SELECT
    COUNT(*) AS total_cleaned_records,
    SUM(valid_coordinates = 1) AS valid_records,
    SUM(valid_coordinates = 0) AS flagged_records
FROM vw_geolocation_clean;

-- B. Verify geographical lookup coverage

SELECT
    'customers' AS table_name,
    COUNT(*) AS total_records,
    COUNT(g.geolocation_zip_code_prefix) AS matched_records,
    SUM(g.geolocation_zip_code_prefix IS NULL) AS unmatched_records
FROM customers c
LEFT JOIN vw_geolocation_zip_lookup g
    ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix

UNION ALL

SELECT
    'sellers',
    COUNT(*),
    COUNT(g.geolocation_zip_code_prefix),
    SUM(g.geolocation_zip_code_prefix IS NULL)
FROM sellers s
LEFT JOIN vw_geolocation_zip_lookup g
    ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix;
    
    -- C. Consolidated cleaning summary

SELECT
    'Product category translations' AS dataset,
    (SELECT COUNT(*) FROM category_translation) AS original_rows,
    (SELECT COUNT(*) FROM vw_category_translation_clean) AS cleaned_rows

UNION ALL

SELECT
    'Products',
    (SELECT COUNT(*) FROM products),
    (SELECT COUNT(*) FROM vw_products_clean)

UNION ALL

SELECT
    'Geolocation',
    (SELECT COUNT(*) FROM geolocation),
    (SELECT COUNT(*) FROM vw_geolocation_clean)

UNION ALL

SELECT
    'Geolocation ZIP lookup',
    (SELECT COUNT(DISTINCT geolocation_zip_code_prefix)
     FROM geolocation),
    (SELECT COUNT(*) FROM vw_geolocation_zip_lookup);
    
    