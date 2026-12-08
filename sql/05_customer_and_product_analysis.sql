use ecommerce_analytics;

-- CUSTOMER ANALYSIS
-- unique customers that placed order
SELECT 
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM cleaned_customers;

-- grouping customers based on the no of orders they placed
WITH order_count_per_customer AS(
SELECT 
    c.customer_unique_id,
    COUNT(o.order_id) AS num_of_orders
FROM cleaned_customers c
JOIN cleaned_orders o
   USING (customer_id)
GROUP BY customer_unique_id
), customer_classification AS(
SELECT customer_unique_id,
       CASE
          WHEN num_of_orders = 1
              THEN 'one time customer'
		  WHEN num_of_orders > 1
              THEN 'repeated customer'
		  ELSE null
		END AS customer_type
FROM order_count_per_customer
)
SELECT 
     customer_type,
     COUNT(*) AS total_num,
     ROUND(
         COUNT(*)/SUM(COUNT(*)) OVER()*100,2 ) AS percentage   -- purchase rate
FROM customer_classification
GROUP BY customer_type;

WITH customer_analysis AS(
SELECT 
    c.customer_unique_id,
    COUNT(o.order_id) AS num_of_orders
FROM cleaned_customers c
JOIN cleaned_orders o
   USING (customer_id)
GROUP BY c.customer_unique_id
)
SELECT *,
      AVG(num_of_orders) OVER() AS avg_order,
      DENSE_RANK() OVER(ORDER BY num_of_orders DESC) AS ranking
FROM customer_analysis
ORDER BY num_of_orders DESC;

-- customer revenue analysis
CREATE OR REPLACE VIEW customer_revenue_view AS
SELECT 
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS revenue,
        DENSE_RANK() OVER(ORDER BY SUM(oi.price) DESC) AS top_paying_customers
FROM cleaned_customers c
JOIN cleaned_orders o
       USING (customer_id)
JOIN cleaned_order_items oi
       USING (order_id)
GROUP BY c.customer_unique_id
ORDER BY revenue DESC;

-- percentage contribution
SELECT customer_unique_id, revenue,
    ROUND(revenue/ SUM(revenue) OVER()*100,2) AS contribution
FROM customer_revenue_view;
    
-- avg order value (AOV) 
WITH customer_revenue AS(
SELECT 
   c.customer_unique_id,
   COUNT(DISTINCT o.order_id) AS total_orders,
   SUM(oi.price) AS revenue
FROM cleaned_customers c
JOIN cleaned_orders o
	USING (customer_id)
JOIN cleaned_order_items oi
       USING (order_id)
GROUP BY c.customer_unique_id
)
SELECT customer_unique_id,
    ROUND(revenue/ total_orders, 2) AS aov
FROM customer_revenue
ORDER BY aov DESC;

-- customer lifespan analysis
WITH purchase_lifespan AS (
SELECT 
    c.customer_unique_id,
    MIN(o.order_purchase_timestamp) AS first_day,
    MAX(o.order_purchase_timestamp) AS last_day
FROM cleaned_customers c
JOIN cleaned_orders o
	  USING (customer_id)
GROUP BY c.customer_unique_id
)
SELECT *,
     DATEDIFF(last_day,first_day) AS lifespan
FROM purchase_lifespan
ORDER BY lifespan DESC;

-- monthly customer acquisition
WITH new_customer AS (
SELECT 
    c.customer_unique_id,
    MIN(o.order_purchase_timestamp) AS first_day,
    YEAR(MIN(o.order_purchase_timestamp)) AS year,
    MONTH(MIN(o.order_purchase_timestamp))  AS month,
    MONTHNAME(MIN(o.order_purchase_timestamp)) AS monthname
FROM cleaned_customers c
JOIN cleaned_orders o
	  USING (customer_id)
GROUP BY c.customer_unique_id
)
SELECT 
     year,
     month,
     monthname,
     COUNT(*) AS new_customers
FROM new_customer
GROUP BY year,month,monthname
ORDER BY year, month;
	
-- customer cohort retention analysis
WITH first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_purchase_date,
        DATE_FORMAT(
            MIN(o.order_purchase_timestamp), '%Y-%m'
        ) AS cohort_month
    FROM cleaned_customers c
    JOIN cleaned_orders o
        USING (customer_id)
    GROUP BY c.customer_unique_id
),

monthly_activity AS (
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_FORMAT(
            o.order_purchase_timestamp, '%Y-%m'
        ) AS activity_month
    FROM cleaned_customers c
    JOIN cleaned_orders o
        USING (customer_id)
),

cohort_activity AS (
    SELECT
        fp.cohort_month,
        ma.activity_month,
        fp.customer_unique_id,
        TIMESTAMPDIFF(
            MONTH,
            STR_TO_DATE(CONCAT(fp.cohort_month, '-01'), '%Y-%m-%d'),
            STR_TO_DATE(CONCAT(ma.activity_month, '-01'), '%Y-%m-%d')
        ) AS month_number
    FROM first_purchase fp
    JOIN monthly_activity ma
        ON fp.customer_unique_id = ma.customer_unique_id
),

retention AS (
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT customer_unique_id) AS retained_customers
    FROM cohort_activity
    GROUP BY cohort_month, month_number
)

-- Final retention percentage
SELECT
    cohort_month,
    month_number,
    retained_customers,
    MAX(
        CASE WHEN month_number = 0
        THEN retained_customers
        END
    ) OVER (PARTITION BY cohort_month) AS cohort_size,

    ROUND(
        retained_customers * 100.0 /
        MAX(
            CASE WHEN month_number = 0
            THEN retained_customers
            END
        ) OVER (PARTITION BY cohort_month),
        2
    ) AS retention_rate

FROM retention
ORDER BY cohort_month, month_number;
     

-- PRODUCT ANALYSIS

SELECT DISTINCT product_category_name
FROM cleaned_products;

SELECT COUNT(DISTINCT product_category_name)
FROM cleaned_products;

WITH product_in_each_category AS(
SELECT
    product_category_name,
    COUNT(*) AS product_count
FROM cleaned_products
GROUP BY product_category_name
)
SELECT 
    product_category_name,
    product_count,
    ROUND(product_count/SUM(product_count)OVER()*100,2) AS percentage
FROM product_in_each_category
ORDER BY percentage DESC;

-- highest revenue categories
WITH revenue AS (
SELECT 
    p.product_category_name,
    ct.product_category_name_english,
    SUM(o.price) AS revenue
FROM cleaned_order_items o
JOIN cleaned_products p
USING (product_id)
JOIN cleaned_category_translation ct
USING (product_category_name)
GROUP BY p.product_category_name
)
SELECT *,
    ROUND(revenue/SUM(revenue) OVER() * 100, 2) AS contribution
FROM revenue
ORDER BY contribution DESC;

-- Average selling price by product category
SELECT
    p.product_category_name,
    ct.product_category_name_english,
    ROUND(AVG(o.price), 2) AS average_selling_price
FROM cleaned_order_items o
JOIN cleaned_products p
    USING (product_id)
JOIN cleaned_category_translation ct
    USING (product_category_name)
GROUP BY
    p.product_category_name,
    ct.product_category_name_english
ORDER BY average_selling_price DESC;

-- price variation
WITH price_analysis AS(
SELECT
    p.product_category_name,
    ct.product_category_name_english,
    ROUND(MIN(o.price),2) AS min,
    ROUND(MAX(o.price),2) AS max,
    ROUND(AVG(o.price),2) AS avg_selling_price
FROM cleaned_products p
JOIN cleaned_order_items o
USING (product_id)
JOIN cleaned_category_translation ct
USING (product_category_name)
GROUP BY
    p.product_category_name,
    ct.product_category_name_english
)
SELECT *,
      max-min AS price_range
FROM price_analysis
ORDER BY price_range DESC;

-- volume
SELECT
  p.product_category_name,
  ct.product_category_name_english,
  SUM(o.price) AS revenue,
  COUNT(product_id) AS units_sold,
  ROUND(SUM(o.price)/COUNT(product_id),2) AS average_selling_price
FROM cleaned_products p
JOIN cleaned_order_items o
USING (product_id)
JOIN cleaned_category_translation ct
USING (product_category_name)
GROUP BY
  p.product_category_name,
  ct.product_category_name_english
ORDER BY units_sold DESC;

SELECT
  p.product_category_name,
  ct.product_category_name_english,
  SUM(o.freight_value) AS freight_revenue,
  AVG(o.freight_value) AS avg_freight_cost
FROM cleaned_products p
JOIN cleaned_order_items o
USING (product_id)
JOIN cleaned_category_translation ct
USING (product_category_name)
GROUP BY
  p.product_category_name,
  ct.product_category_name_english
ORDER BY freight_revenue DESC;

-- freight value vs weight
SELECT 
    p.product_category_name,
    ct.product_category_name_english,
    ROUND(AVG(p.product_weight_g), 2) AS avg_product_weight,
    ROUND(AVG(o.freight_value), 2) AS avg_freight_cost
FROM cleaned_products p
JOIN cleaned_order_items o
    USING (product_id)
JOIN cleaned_category_translation ct
    USING (product_category_name)
GROUP BY
    p.product_category_name,
    ct.product_category_name_english
ORDER BY avg_product_weight DESC;
   
WITH monthly_revenue AS(
SELECT 
    p.product_category_name,
    ct.product_category_name_english,
    YEAR(o.order_purchase_timestamp) AS year,
    MONTH(o.order_purchase_timestamp) AS month,
    MONTHNAME(o.order_purchase_timestamp) AS monthname,
    SUM(oi.price) AS revenue
FROM cleaned_products p
JOIN cleaned_order_items oi USING(product_id)
JOIN cleaned_orders o USING(order_id)
JOIN cleaned_category_translation ct USING(product_category_name)
GROUP BY p.product_category_name, ct.product_category_name_english,
      year, month, monthname
ORDER BY p.product_category_name, year, month, monthname
),
previous_month_revenue AS (
SELECT *,
    LAG(revenue) OVER(PARTITION BY product_category_name ORDER BY year, month) AS previous_revenue
FROM monthly_revenue
)
SELECT * ,
     ROUND((revenue - previous_revenue)/NULLIF(previous_revenue, 0) * 100,2) as mom_growth
FROM previous_month_revenue;

-- demand trend
WITH monthly_demand AS (
    SELECT
        p.product_category_name,
        ct.product_category_name_english,
        YEAR(o.order_purchase_timestamp) AS year,
        MONTH(o.order_purchase_timestamp) AS month,
        MONTHNAME(o.order_purchase_timestamp) AS month_name,
        COUNT(oi.product_id) AS units_sold
    FROM cleaned_order_items oi
    JOIN cleaned_products p USING (product_id)
    JOIN cleaned_orders o USING (order_id)
    JOIN cleaned_category_translation ct USING (product_category_name)
    GROUP BY
        p.product_category_name,
        ct.product_category_name_english,
        year,
        month,
        month_name
),
demand_growth AS (
    SELECT *,
        LAG(units_sold) OVER (
            PARTITION BY product_category_name
            ORDER BY year, month
        ) AS previous_month_units
    FROM monthly_demand
)
SELECT *,
    ROUND(
        (units_sold - previous_month_units) * 100.0 /
        NULLIF(previous_month_units, 0),
        2
    ) AS demand_growth_percentage
FROM demand_growth
ORDER BY product_category_name, year, month;

SELECT
    p.product_category_name,
    ct.product_category_name_english,
    COUNT(p.product_id) AS total_products,
    ROUND(AVG(p.product_description_length), 2)
        AS avg_description_length,
    ROUND(AVG(p.product_photos_qty), 2)
        AS avg_photos_per_product,
    ROUND(
        SUM(p.product_description_length IS NULL) * 100.0 /
        COUNT(p.product_id), 2
    ) AS missing_description_percentage,
    ROUND(
        SUM(p.product_photos_qty IS NULL) * 100.0 /
        COUNT(p.product_id), 2
    ) AS missing_photos_percentage
FROM cleaned_products p
JOIN cleaned_category_translation ct
    USING (product_category_name)
GROUP BY
    p.product_category_name,
    ct.product_category_name_english
ORDER BY total_products DESC;

