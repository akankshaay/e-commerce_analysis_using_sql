use ecommerce_analytics;

-- How many orders were placed?
SELECT
   COUNT(*) AS total_orders
FROM cleaned_orders;

-- product sales
SELECT 
   SUM(price) AS product_sales
FROM cleaned_order_items;

-- total freight value
SELECT 
   SUM(freight_value) AS total_freight_value
FROM cleaned_order_items;

-- total order value
SELECT 
   SUM(price + freight_value) AS total_order_value
FROM cleaned_order_items;

-- average order value
SELECT 
   AVG(order_value) AS aov
FROM (SELECT 
         order_id,
         SUM(price + freight_value) AS order_value
      FROM cleaned_order_items
      GROUP BY order_id
) AS order_summary;

SELECT 
   COUNT(DISTINCT order_item_id) AS unique_items
FROM cleaned_order_items;

-- avg items per order
SELECT 
   order_id,
   COUNT(order_item_id) AS items_per_order_id
FROM cleaned_order_items
GROUP BY order_id
ORDER BY items_per_order_id DESC;

SELECT 
    AVG(items_per_order_id) AS avg_items_per_order
FROM(
   SELECT 
     order_id,
    COUNT(order_item_id) AS items_per_order_id
  FROM cleaned_order_items
  GROUP BY order_id
) AS items_summary;

-- avg daily revenue
SELECT 
   DATE(o.order_purchase_timestamp) AS date_of_purchase,
   SUM(oi.price) AS sales_per_day
FROM cleaned_orders o
LEFT JOIN cleaned_order_items oi
   USING (order_id)
GROUP BY DATE(o.order_purchase_timestamp)
ORDER BY sales_per_day DESC;

SELECT 
    AVG(sales_per_day) AS avg_daily_revenue
FROM (SELECT 
         DATE(o.order_purchase_timestamp) AS date_of_purchase,
         SUM(oi.price) AS sales_per_day
     FROM cleaned_orders o
     LEFT JOIN cleaned_order_items oi
		 USING (order_id)
     GROUP BY DATE(o.order_purchase_timestamp)
) AS daily_revenue;

-- monthly revenue

CREATE OR REPLACE VIEW monthly_revenue AS
SELECT
    YEAR(o.order_purchase_timestamp) AS year,
    MONTH(o.order_purchase_timestamp) AS month,
    MONTHNAME(o.order_purchase_timestamp) AS month_name,
    SUM(oi.price) AS revenue
FROM cleaned_orders o
LEFT JOIN cleaned_order_items oi
    USING (order_id)
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp),
    MONTHNAME(o.order_purchase_timestamp);

-- month over month revenue growth
WITH monthly_sales AS(
    SELECT * 
    FROM monthly_revenue
),
previous_revenue AS (
    SELECT *,
	  LAG(revenue) OVER(ORDER BY year, month) AS previous_month_revenue
      FROM monthly_sales
)
SELECT *,
	ROUND(((revenue - previous_month_revenue) / NULLIF(previous_month_revenue,0))*100,2) AS growth_percentage
FROM previous_revenue
ORDER BY year, month;

-- monthly no. of orders
CREATE OR REPLACE VIEW monthly_orders AS
SELECT
    YEAR(order_purchase_timestamp) AS year,
    MONTH(order_purchase_timestamp) AS month,
    MONTHNAME(order_purchase_timestamp) AS monthname,
    COUNT(DISTINCT order_id) AS no_of_orders
FROM cleaned_orders
GROUP BY YEAR(order_purchase_timestamp), MONTH(order_purchase_timestamp), MONTHNAME(order_purchase_timestamp)
ORDER BY year, month;

-- month over month order growth
WITH orders AS (
    SELECT *
    FROM monthly_orders
),
previous_orders_num AS (
    SELECT *,
       LAG(no_of_orders) OVER(ORDER BY year, month) AS previous
    FROM orders
)
SELECT *,
   ROUND(
     (no_of_orders - previous) / NULLIF(previous, 0) * 100,2) AS order_growth_percentage 
FROM previous_orders_num
ORDER BY year, month;

-- highest and lowest revenue months
WITH monthly_sales AS(
    SELECT * 
    FROM monthly_revenue
)
SELECT *,
    DENSE_RANK() OVER(ORDER BY revenue DESC) AS revenue_rank
FROM monthly_sales;

-- Monthly AOV and MoM AOV Growth
WITH monthly_freight AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS year,
        MONTH(o.order_purchase_timestamp) AS month,
        SUM(oi.freight_value) AS total_freight
    FROM cleaned_orders o
    LEFT JOIN cleaned_order_items oi USING (order_id)
    GROUP BY year, month
),
monthly_orders_count AS (
    SELECT
        YEAR(order_purchase_timestamp) AS year,
        MONTH(order_purchase_timestamp) AS month,
        COUNT(DISTINCT order_id) AS total_orders
    FROM cleaned_orders
    GROUP BY year, month
),
monthly_aov AS (
    SELECT
        mr.year,
        mr.month,
        mr.month_name,
        ROUND(
            (mr.revenue + mf.total_freight) / moc.total_orders, 2
        ) AS aov
    FROM monthly_revenue mr
    JOIN monthly_freight mf
        ON mr.year = mf.year AND mr.month = mf.month
    JOIN monthly_orders_count moc
        ON mr.year = moc.year AND mr.month = moc.month
),
aov_growth AS (
    SELECT *,
        LAG(aov) OVER (ORDER BY year, month) AS previous_aov
    FROM monthly_aov
)
SELECT *,
    ROUND(
        (aov - previous_aov) / NULLIF(previous_aov, 0) * 100,
        2
    ) AS aov_growth_percentage
FROM aov_growth
ORDER BY year, month;

-- yearly revenue 
CREATE OR REPLACE VIEW yearly_revenue AS
SELECT
      YEAR(o.order_purchase_timestamp) AS year,
      SUM(oi.price) AS revenue
FROM cleaned_orders o
LEFT JOIN cleaned_order_items oi
      USING (order_id)
GROUP BY YEAR(o.order_purchase_timestamp);

-- yearly revenue contribution
WITH year_revenue AS (
    SELECT *
    FROM yearly_revenue
), 
total_revenue AS (
    SELECT *,
       SUM(revenue) OVER() AS total_revenue
    FROM year_revenue
)
SELECT *,
    ROUND(revenue/total_revenue*100,2)  AS yearly_contri
FROM total_revenue;

-- monthly revenue contribution
WITH monthly_sales AS (
    SELECT *
    FROM monthly_revenue
),
total_month_revenue AS(
    SELECT *,
         SUM(revenue) OVER() AS total_month_revenue
    FROM monthly_sales
)
SELECT *,
     ROUND(revenue/total_month_revenue*100,2) AS monthly_revenue_contribution
FROM total_month_revenue;

-- yearly growth
WITH previous AS(
SELECT *,
      LAG(revenue) OVER(ORDER BY year) AS previous_revenue
FROM yearly_revenue
)
SELECT *,
      ROUND((revenue - previous_revenue)/ NULLIF(previous_revenue,0)*100,2) AS growth
FROM previous;

-- top 5 revenue dates
SELECT 
    DATE(order_purchase_timestamp) AS date_of_purchase,
    SUM(price) AS revenue
FROM cleaned_orders o
LEFT JOIN cleaned_order_items oi
     USING (order_id)
GROUP BY DATE(order_purchase_timestamp)
ORDER BY revenue DESC
LIMIT 5;

-- payment method analysis
WITH payment_analysis AS(
SELECT 
    payment_type,
    COUNT(*) AS total_transactions,
    SUM(payment_value) AS total_payment,
    AVG(payment_value) AS avg_payment
FROM cleaned_payments
GROUP BY payment_type
), payment_type_contri AS (
SELECT *,
      ROUND(total_payment/SUM(total_payment) OVER()*100,2) AS contribution
FROM payment_analysis
)
SELECT *,
     DENSE_RANK() OVER(ORDER BY contribution DESC) AS ranking
FROM payment_type_contri;

-- order status analysis
WITH status_analysis AS (
SELECT 
     o.order_status,
     COUNT(DISTINCT order_id) as numbers,
     SUM(oi.price) AS total_revenue
FROM cleaned_orders o
LEFT JOIN cleaned_order_items oi
     USING(order_id)
GROUP BY o.order_status
)
SELECT *,	
     ROUND(total_revenue/numbers,2) AS aov,
     ROUND(numbers/SUM(numbers) OVER()*100,2) AS order_contribution,
     ROUND(total_revenue/SUM(total_revenue) OVER()*100,2) AS revenue_contribution,
     RANK() OVER(ORDER BY total_revenue DESC) AS ranks
FROM status_analysis;

-- high value order analysis
WITH order_value AS (
SELECT 
     o.order_id,
     SUM(oi.price) AS price
FROM cleaned_orders o
LEFT JOIN cleaned_order_items oi
     USING(order_id)
GROUP BY order_id
), order_segments AS (
SELECT *,
      CASE
         WHEN price < 500
           THEN 'low_value'
        WHEN price BETWEEN 500 AND 2000
           THEN 'medium_value'
		WHEN price > 2000
           THEN 'high_value'
		ELSE NULL
		END AS segments
FROM order_value
)
SELECT segments,
       COUNT(order_id) AS total_orders,
       SUM(price) AS total_value,
       ROUND(SUM(price)/SUM(SUM(price)) OVER()*100,2) AS contri
FROM order_segments
GROUP BY segments;

-- revenue concentration
WITH order_revenue AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS revenue
    FROM cleaned_order_items
    GROUP BY order_id
),
ranked_orders AS (
    SELECT
        order_id,
        revenue,
        DENSE_RANK() OVER (ORDER BY revenue DESC) AS revenue_rank,
        ROUND(
            revenue / SUM(revenue) OVER () * 100, 2
        ) AS revenue_contribution
    FROM order_revenue
),
cumulative_revenue AS (
    SELECT *,
        ROUND(
            SUM(revenue_contribution) OVER (
                ORDER BY revenue DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ), 2
        ) AS cumulative_revenue_percentage
    FROM ranked_orders
)
SELECT *
FROM cumulative_revenue
ORDER BY revenue_rank;

WITH order_revenue AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS revenue
    FROM cleaned_order_items
    GROUP BY order_id
),
ranked_orders AS (
    SELECT
        order_id,
        revenue,
        ROW_NUMBER() OVER (ORDER BY revenue DESC) AS revenue_rank,
        SUM(revenue) OVER (
            ORDER BY revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue,
        SUM(revenue) OVER () AS total_revenue
    FROM order_revenue
),
pareto AS (
    SELECT *,
        cumulative_revenue / total_revenue * 100 AS cumulative_percentage
    FROM ranked_orders
)
SELECT
    COUNT(*) AS orders_needed_for_80_percent,
    ROUND(
        COUNT(*) / (SELECT COUNT(*) FROM order_revenue) * 100, 2
    ) AS percentage_of_total_orders
FROM pareto
WHERE cumulative_percentage - (revenue / total_revenue * 100) < 80;

SELECT
    DAYNAME(o.order_purchase_timestamp) AS weekday,
    DAYOFWEEK(o.order_purchase_timestamp) AS weekday_number,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_item_value
FROM cleaned_orders o
LEFT JOIN cleaned_order_items oi
    USING (order_id)
GROUP BY
    DAYNAME(o.order_purchase_timestamp),
    DAYOFWEEK(o.order_purchase_timestamp)
ORDER BY weekday_number;
