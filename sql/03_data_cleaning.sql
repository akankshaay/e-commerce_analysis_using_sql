USE ecommerce_analytics;

-- 1. ORDERS TABLE

CREATE TABLE cleaned_orders
LIKE orders; 

INSERT INTO cleaned_orders
SELECT *
FROM ORDERS;

SELECT
    (SELECT COUNT(*) FROM orders) AS original_count,
    (SELECT COUNT(*) FROM cleaned_orders) AS cleaned_count;

-- missing values investigation
SELECT
   order_status,
   SUM(order_approved_at IS NULL) AS missing_approval_dates,
   SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_dates,
   SUM(order_delivered_customer_date IS NULL) AS missing_customer_delivery_dates
FROM cleaned_orders
GROUP BY order_status;
 
 SELECT * 
 FROM cleaned_orders
 WHERE order_status = 'delivered' 
     AND (order_approved_at IS NULL OR order_delivered_carrier_date IS NULL OR order_delivered_customer_date IS NULL);

-- invalid date sequences
-- Identify all orders with invalid date sequences

SELECT *,
    CASE
        WHEN order_approved_at IS NOT NULL
         AND order_delivered_carrier_date IS NOT NULL
         AND order_delivered_carrier_date < order_approved_at
            THEN 'Carrier before approval'

        WHEN order_status = 'delivered'
         AND order_delivered_carrier_date IS NOT NULL
         AND order_delivered_customer_date IS NOT NULL
         AND order_delivered_customer_date < order_delivered_carrier_date
            THEN 'Delivery before carrier'

        WHEN order_status <> 'delivered'
         AND order_delivered_customer_date IS NOT NULL
            THEN 'Delivery date with non-delivered status'
    END AS issue_type
FROM cleaned_orders
WHERE
    (order_approved_at IS NOT NULL
     AND order_delivered_carrier_date IS NOT NULL
     AND order_delivered_carrier_date < order_approved_at)

    OR
    (order_status = 'delivered'
     AND order_delivered_carrier_date IS NOT NULL
     AND order_delivered_customer_date IS NOT NULL
     AND order_delivered_customer_date < order_delivered_carrier_date)

    OR
    (order_status <> 'delivered'
     AND order_delivered_customer_date IS NOT NULL);



-- PRODUCTS TABLE

CREATE TABLE cleaned_products
LIKE products;

INSERT INTO cleaned_products
SELECT * 
FROM products;

-- missing values
SELECT *
FROM cleaned_products
WHERE product_weight_g IS NULL OR product_length_cm IS NULL OR product_height_cm IS NULL OR product_width_cm IS NULL;

SELECT COUNT(*) AS order_item_references
FROM order_items
WHERE product_id = '5eb564652db742ff8f28759cd8d2652a';

-- invalid weight
SELECT *
FROM cleaned_products
WHERE product_weight_g = 0;

UPDATE cleaned_products
SET product_weight_g = NULL
WHERE product_weight_g = 0;

SELECT COUNT(*) AS zero_weights
FROM cleaned_products
WHERE product_weight_g = 0;



-- CUSTOMERS TABLE

CREATE TABLE cleaned_customers
LIKE customers;

INSERT INTO cleaned_customers
SELECT *
FROM customers;



-- ORDER_ITEMS TABLE

CREATE TABLE cleaned_order_items LIKE order_items;

INSERT INTO cleaned_order_items
SELECT *
FROM order_items;



-- PAYMENTS TABLE

CREATE TABLE cleaned_payments LIKE payments;

INSERT INTO cleaned_payments
SELECT *
FROM payments;

SELECT *
FROM cleaned_payments
WHERE payment_value = 0
   OR payment_installments = 0;
   
UPDATE cleaned_payments
SET payment_installments = NULL
WHERE payment_type = 'credit_card'
  AND payment_installments = 0
  AND payment_value > 0;
  
SELECT COUNT(*)
FROM cleaned_payments
WHERE payment_installments = 0 AND payment_value > 0;


-- REVIEWS TABLE

CREATE TABLE cleaned_reviews LIKE reviews;

INSERT INTO cleaned_reviews
SELECT *
FROM reviews;

SELECT *
FROM cleaned_reviews
WHERE review_id = 'c444278834184f72b1484dfe47de7f97';

SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp,
    COUNT(*) AS occurrences
FROM cleaned_reviews
GROUP BY
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
HAVING COUNT(*) > 1;



-- SELLERS TABLE

CREATE TABLE cleaned_sellers LIKE sellers;

INSERT INTO cleaned_sellers
SELECT *
FROM sellers;



-- GEOLOCATION TABLE

CREATE TABLE cleaned_geolocation LIKE geolocation;

INSERT INTO cleaned_geolocation
SELECT *
FROM geolocation;

SELECT *
FROM cleaned_geolocation
WHERE geolocation_zip_code_prefix = 88220;

CREATE TABLE geolocation_deduplicated AS
SELECT DISTINCT *
FROM cleaned_geolocation;

SELECT COUNT(*) AS total_rows
FROM geolocation_deduplicated;

SELECT
    COUNT(*) AS remaining_duplicate_groups
FROM (
    SELECT
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    FROM geolocation_deduplicated
    GROUP BY
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    HAVING COUNT(*) > 1
) AS duplicates;

DROP TABLE cleaned_geolocation;

RENAME TABLE geolocation_deduplicated TO cleaned_geolocation;



-- CATEGORY TRANSLATION

CREATE TABLE cleaned_category_translation
LIKE category_translation;

INSERT INTO cleaned_category_translation
SELECT *
FROM category_translation;

INSERT INTO cleaned_category_translation
(product_category_name, product_category_name_english)
VALUES
('pc_gamer', 'PC gaming'),
('portateis_cozinha_e_preparadores_de_alimentos',
 'Portable kitchen and food processors');


/*
DATA CLEANING SUMMARY

1. Created separate cleaned tables for all source tables, preserving the original raw data.

2. ORDERS:
   - Investigated missing timestamps and invalid date sequences.
   - Retained records without artificially modifying dates.

3. PRODUCTS:
   - Converted 4 zero product weights to NULL.
   - Retained incomplete product records.

4. CUSTOMERS:
   - No modifications required.

5. ORDER_ITEMS:
   - No missing values, duplicate combinations or invalid numerical values found.
   - No modifications required.

6. PAYMENTS:
   - Converted 2 invalid zero installment values to NULL.
   - Retained all zero payment records.

7. REVIEWS:
   - Investigated repeated review IDs.
   - No exact duplicate rows found.
   - No modifications required.

8. SELLERS:
   - No data-quality issues requiring modification.

9. GEOLOCATION:
   - Removed exact duplicate records using SELECT DISTINCT.
   - Retained unique location combinations.

10. CATEGORY TRANSLATION:
    - Added English translations for 2 missing product categories.

CONCLUSION:
Data cleaning was performed to address identified data-quality issues while preserving valid records and the original raw data.

*/

