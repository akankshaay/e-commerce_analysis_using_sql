USE ecommerce_analytics;

SELECT COUNT(DISTINCT review_id) AS total_reviews,
    ROUND(AVG(review_score),2) AS avg_review_score
FROM cleaned_reviews;

SELECT 
    review_score,
    COUNT(*) AS total,
    ROUND(COUNT(*)*100.0 / SUM(COUNT(*)) OVER(),2) AS pct
FROM cleaned_reviews
GROUP BY review_score
ORDER BY review_score;

-- based on product category
SELECT
    ct.product_category_name_english,
    COUNT(*) AS total_reviews,
    ROUND(AVG(r.review_score),2) AS avg_review_score
FROM cleaned_reviews r
JOIN cleaned_order_items oi USING (order_id)
JOIN cleaned_products p USING (product_id)
JOIN cleaned_category_translation ct USING (product_category_name)
GROUP BY ct.product_category_name_english
HAVING COUNT(*) >= 50
ORDER BY avg_review_score DESC;

-- delivery vs satisfaction
SELECT 
   CASE
     WHEN o.order_delivered_customer_date < o.order_estimated_delivery_date
     THEN 'early delivery'
     WHEN o.order_delivered_customer_date = o.order_estimated_delivery_date
     THEN 'on time delivery'
     ELSE 'late delivery'
   END AS categories,
   COUNT(*) AS total_reviews,
   ROUND(AVG(review_score),2) AS avg_review_score
FROM cleaned_orders o
JOIN cleaned_reviews r
USING (order_id)
WHERE o.order_status = 'delivered'
GROUP BY categories;

-- based on payment type
WITH order_payment AS (
    SELECT DISTINCT
        order_id,
        payment_type
    FROM cleaned_payments
)
SELECT
    p.payment_type,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS avg_score
FROM order_payment p
JOIN cleaned_reviews r
USING (order_id)
GROUP BY p.payment_type
ORDER BY avg_score DESC;

-- monthly trend
SELECT
   YEAR(review_creation_date) AS year,
   MONTH(review_creation_date) AS month,
   MONTHNAME(review_creation_date) AS monthname,
   COUNT(review_score) AS total_reviews,
   ROUND(AVG(review_score),2) AS avg_review_score
FROM cleaned_reviews 
GROUP BY year,month,monthname
ORDER BY year, month;










