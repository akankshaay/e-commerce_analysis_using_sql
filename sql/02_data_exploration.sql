use ecommerce_analytics;

SELECT 'customers' AS table_name, COUNT(*) AS no_of_rows FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;

-- investigating missing values

DESCRIBE customers;


SELECT
    COUNT(*) AS total_records,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(customer_unique_id IS NULL) AS missing_unique_id,
    SUM(customer_zip_code_prefix IS NULL) AS missing_zip,
    SUM(customer_city IS NULL) AS missing_city,
    SUM(customer_state IS NULL) AS missing_state
FROM customers;

SELECT
    COUNT(*) AS total_records,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(order_status IS NULL) AS missing_status,
    SUM(order_purchase_timestamp IS NULL) AS missing_purchase_date,
    SUM(order_approved_at IS NULL) AS missing_approval_date,             
    SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_date,   
    SUM(order_delivered_customer_date IS NULL) AS missing_delivery_date, 
    SUM(order_estimated_delivery_date IS NULL) AS missing_estimated_date
FROM orders;

SELECT
    COUNT(*) AS total_records,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(order_item_id IS NULL) AS missing_item_id,
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(seller_id IS NULL) AS missing_seller_id,
    SUM(price IS NULL) AS missing_price,
    SUM(freight_value IS NULL) AS missing_freight
FROM order_items;

SELECT
    COUNT(*) AS total_records,
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(product_category_name IS NULL) AS missing_category,
    SUM(product_name_length IS NULL) AS missing_name_length,    
    SUM(product_description_length IS NULL) AS missing_description_length, 
    SUM(product_photos_qty IS NULL) AS missing_photos,  
    SUM(product_weight_g IS NULL) AS missing_weight,   
    SUM(product_length_cm IS NULL) AS missing_length, 
    SUM(product_height_cm IS NULL) AS missing_height,  
    SUM(product_width_cm IS NULL) AS missing_width   
FROM products;

SELECT
    COUNT(*) AS total_records,
    SUM(seller_id IS NULL) AS missing_seller_id,
    SUM(seller_zip_code_prefix IS NULL) AS missing_zip,
    SUM(seller_city IS NULL) AS missing_city,
    SUM(seller_state IS NULL) AS missing_state
FROM sellers;

SELECT
    COUNT(*) AS total_records,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(payment_sequential IS NULL) AS missing_payment_sequential,
    SUM(payment_type IS NULL) AS missing_payment_type,
    SUM(payment_installments IS NULL) AS missing_installments,
    SUM(payment_value IS NULL) AS missing_payment_value
FROM payments;

SELECT
    COUNT(*) AS total_records,
    SUM(review_id IS NULL) AS missing_review_id,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(review_score IS NULL) AS missing_review_score,
    SUM(review_comment_title IS NULL) AS missing_title,
    SUM(review_comment_message IS NULL) AS missing_message,
    SUM(review_creation_date IS NULL) AS missing_creation_date,
    SUM(review_answer_timestamp IS NULL) AS missing_answer_timestamp
FROM reviews;

SELECT
    COUNT(*) AS total_records,
    SUM(geolocation_zip_code_prefix IS NULL) AS missing_zip,
    SUM(geolocation_lat IS NULL) AS missing_latitude,
    SUM(geolocation_lng IS NULL) AS missing_longitude,
    SUM(geolocation_city IS NULL) AS missing_city,
    SUM(geolocation_state IS NULL) AS missing_state
FROM geolocation;

SELECT
    COUNT(*) AS total_records,
    SUM(product_category_name IS NULL) AS missing_category_name,
    SUM(product_category_name_english IS NULL) AS missing_english_translation
FROM category_translation;


-- duplicate analysis

SELECT 
    customer_id, 
    COUNT(*) AS occurences
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;
   
SELECT
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(DISTINCT customer_id) AS total_customers
FROM customers;

-- duplicate customer records using customer_unique_id
SELECT
    customer_unique_id,
    COUNT(*) AS total_records
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(*) > 1
ORDER BY total_records DESC;
         
SELECT COUNT(*) AS repeat_customer_identities
FROM (
    SELECT customer_unique_id
    FROM customers
    GROUP BY customer_unique_id
    HAVING COUNT(*) > 1
) AS duplicate_customers;

SELECT
    order_id,
    COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS occurrences
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

SELECT
    product_id,
    COUNT(*) AS occurrences
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT
    seller_id,
    COUNT(*) AS occurrences
FROM sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;

SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS occurrences
FROM payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

SELECT
    review_id,
    COUNT(*) AS occurrences
FROM reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurRences DESC;

-- total num of duplicate ids
SELECT COUNT(*)
FROM (SELECT
          review_id,
          COUNT(*) AS occurrences
  FROM reviews
  GROUP BY review_id 
  HAVING COUNT(*) > 1)
AS duplicates;

SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state,
    COUNT(*) AS occurrences
FROM geolocation
GROUP BY
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 20;

SELECT COUNT(*) AS duplicate_groups
FROM (
    SELECT
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    FROM cleaned_geolocation
    GROUP BY
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT
    product_category_name,
    COUNT(*) AS occurrences
FROM category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;


-- date & timestamp validation

-- orders table
-- Approval before purchase
SELECT COUNT(*) AS invalid_approval_dates
FROM cleaned_orders
WHERE order_approved_at < order_purchase_timestamp;

-- Carrier date before approval date
SELECT COUNT(*) AS invalid_carrier_dates
FROM cleaned_orders
WHERE order_approved_at IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL
  AND order_delivered_carrier_date < order_approved_at;

-- Customer delivery before carrier date
SELECT COUNT(*) AS invalid_delivery_dates
FROM cleaned_orders
WHERE order_status = 'delivered'
  AND order_delivered_carrier_date IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date < order_delivered_carrier_date;

-- Delivery date recorded for non-delivered orders
SELECT COUNT(*) AS non_delivered_with_delivery_date
FROM cleaned_orders
WHERE order_status <> 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
  
-- review table
SELECT COUNT(*) AS invalid_reviews 
FROM reviews
WHERE review_creation_date > review_answer_timestamp;

-- order date range
SELECT
    MIN(order_purchase_timestamp) AS first_order,
    MAX(order_purchase_timestamp) AS last_order
FROM orders;


-- refrential integrity (relationships)
SELECT COUNT(*) AS unmatched_orders
FROM order_items oi
LEFT JOIN orders o
    ON o.order_id = oi.order_id
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS unmatched_products
FROM order_items oi
LEFT JOIN products p
    USING (product_id)
WHERE p.product_id IS NULL;

SELECT COUNT(*) AS unmatched_sellers
FROM order_items oi
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

SELECT COUNT(*) AS unmatched_payment_orders
FROM payments p 
LEFT JOIN orders o
   USING (order_id)
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS unmatched_reviews
FROM reviews r
LEFT JOIN orders o
   USING (order_id)
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS unmatched_customers
FROM orders o
LEFT JOIN customers c
    USING (customer_id)
WHERE c.customer_id IS NULL
  AND o.customer_id IS NOT NULL;

SELECT COUNT(*) AS untranslated_categories
FROM products p
LEFT JOIN category_translation ct
    USING (product_category_name)
WHERE ct.product_category_name IS NULL
    AND p.product_category_name IS NOT NULL;

SELECT DISTINCT p.product_category_name 
FROM products p
LEFT JOIN category_translation ct
    USING (product_category_name)
WHERE ct.product_category_name IS NULL
    AND p.product_category_name IS NOT NULL
ORDER BY p.product_category_name;


-- numerical validation

SELECT COUNT(*) AS invalid_prices
FROM order_items
WHERE price <= 0;

SELECT COUNT(*) AS invalid_freight_values
FROM order_items
WHERE freight_value < 0;

SELECT COUNT(*) AS invalid_payments
FROM payments
WHERE payment_value <= 0;

SELECT *
FROM payments
WHERE payment_value <= 0;

SELECT
    op.order_id,
    op.payment_type,
    op.payment_value,
    o.order_status
FROM payments op
JOIN orders o
    ON op.order_id = o.order_id
WHERE op.payment_value = 0;

SELECT COUNT(*) AS invalid_review_scores
FROM reviews
WHERE review_score NOT BETWEEN 1 AND 5;

SELECT COUNT(*) AS invalid_weights
FROM products
WHERE product_weight_g < 0;

SELECT COUNT(*) AS zero_weight_products
FROM products
WHERE product_weight_g = 0;

SELECT
    SUM(product_length_cm < 0) AS invalid_length,
    SUM(product_height_cm < 0) AS invalid_height,
    SUM(product_width_cm < 0) AS invalid_width
FROM products;

SELECT
    SUM(product_length_cm = 0) AS zero_length,
    SUM(product_height_cm = 0) AS zero_height,
    SUM(product_width_cm = 0) AS zero_width
FROM products;

SELECT COUNT(*) AS invalid_installments
FROM payments
WHERE payment_installments <= 0;

SELECT *
FROM payments
WHERE payment_installments <= 0;

SELECT
    payment_installments,
    COUNT(*) AS total_records
FROM payments
GROUP BY payment_installments
ORDER BY payment_installments;

SELECT
     MIN(price) AS min_price,
     MAX(price) AS max_price,
     AVG(price) AS avg_price,
     SUM(price) AS total_product_value
FROM order_items;

SELECT
     MIN(freight_value) AS min_freight_value,
     MAX(freight_value) AS max_freight_value,
     AVG(freight_value) AS avg_freight_value,
     SUM(freight_value) AS total_freight_value
FROM order_items;

SELECT
     MIN(payment_value) AS min_payment_value,
     MAX(payment_value) AS max_payment_value,
     AVG(payment_value) AS avg_payment_value,
     SUM(payment_value) AS total_payment_value
FROM payments;


-- categoeical validation

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

SELECT
    payment_type,
    COUNT(*) AS total_records
FROM payments
GROUP BY payment_type
ORDER BY total_records DESC;

SELECT customer_state,
       COUNT(*) AS total_customers
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC;

SELECT
    COUNT(*) AS invalid_customer_states
FROM customers
WHERE customer_state IS NULL
   OR LENGTH(customer_state) != 2;

SELECT seller_state,
       COUNT(*) AS total_sellers
FROM sellers
GROUP BY seller_state
ORDER BY total_sellers DESC;

SELECT
    COUNT(*) AS invalid_seller_states
FROM sellers
WHERE seller_state IS NULL
   OR LENGTH(seller_state) != 2;

SELECT product_category_name, COUNT(*) AS total_no
FROM products
WHERE product_category_name IS NOT NULL
GROUP BY product_category_name
ORDER BY total_no DESC;

SELECT review_score, COUNT(*) AS frequency
FROM reviews
GROUP BY review_score
ORDER BY frequency DESC;


-- orders by years
SELECT 
    YEAR(order_purchase_timestamp) AS order_year,
    COUNT(*) AS total_recors
FROM orders
GROUP BY YEAR(order_purchase_timestamp)
ORDER BY YEAR(order_purchase_timestamp);

SELECT
    DAYNAME(order_purchase_timestamp) AS order_day,
    DAYOFWEEK(order_purchase_timestamp) AS day_number,
    COUNT(*) AS total_orders
FROM orders
GROUP BY day_number, order_day
ORDER BY day_number;



/* 
Key Findings from Data Exploration

1. Missing Values
   - The `orders` table contains missing values in `order_approved_at`, `order_delivered_carrier_date` and `order_delivered_customer_date`.
   - The `products` table contains missing values in 'product_description_length', 'product_photos_qty', 'product_weight_g', 'product_length_cm',
	 'product_height_cm' and 'product_width_cm'

2. Duplicate Records
   - Duplicate records were identified in the `reviews` and `geolocation` tables.
   - Repeated `customer_unique_id` values were identified in the `customers` table, indicating multiple customer records associated with 
	 the same customer identity.
     
3. Date Validation
   - Invalid date sequences and missing delivery-related timestamps were identified in the `orders` table.

4. Category Translation
   - Two product categories were found without corresponding English translations.

5. Numerical Anomalies
   - Four products have zero weight.
   - Nine payment records have zero payment value.
   - Two payment records have zero installments.
*/
