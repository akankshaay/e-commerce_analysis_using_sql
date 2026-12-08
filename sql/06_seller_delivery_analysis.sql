USE ecommerce_analytics;

-- state level 
WITH seller_count AS (
SELECT 
    seller_state,
    COUNT(DISTINCT seller_id) AS unique_sellers
FROM cleaned_sellers
GROUP BY seller_state
)
SELECT *,
     ROUND(unique_sellers*100.0 / SUM(unique_sellers) OVER(),2) AS percentage_contribution,
     ROUND(SUM(unique_sellers) OVER(ORDER BY unique_sellers DESC, seller_state
       ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) * 100.0 / SUM(unique_sellers) OVER(),2) AS cumulative_percentage
FROM seller_count
ORDER BY percentage_contribution DESC;

-- city level
SELECT
    seller_state,
    seller_city,
    COUNT(DISTINCT seller_id) AS seller_count
FROM cleaned_sellers
GROUP BY seller_state, seller_city
ORDER BY seller_state, seller_city;

SELECT
    seller_state,
    seller_city,
    COUNT(DISTINCT seller_id) AS seller_count
FROM cleaned_sellers
WHERE
    seller_city LIKE '%/%'
    OR seller_city LIKE '%-%'
    OR seller_city LIKE '%,%'
    OR seller_city REGEXP '[0-9@]'
GROUP BY seller_state, seller_city
ORDER BY seller_state, seller_city;

CREATE TABLE seller_city_mapping (
    seller_state VARCHAR(10),
    original_city VARCHAR(255),
    corrected_city VARCHAR(255)
);

INSERT INTO seller_city_mapping
(seller_state, original_city, corrected_city)
VALUES
-- Formatting corrections
('ES', 'cariacica / es', 'cariacica'),
('MG', 'barbacena/ minas gerais', 'barbacena'),
('PR', 'andira-pr', 'andira'),
('PR', 'pinhais/pr', 'pinhais'),
('RJ', 'rio de janeiro / rio de janeiro', 'rio de janeiro'),
('RJ', 'rio de janeiro, rio de janeiro, brasil', 'rio de janeiro'),
('RS', 'novo hamburgo, rio grande do sul, brasil', 'novo hamburgo'),
('SC', 'lages - sc', 'lages'),
('SP', 'auriflama/sp', 'auriflama'),
('SP', 'mogi das cruzes / sp', 'mogi das cruzes'),
('SP', 'sao paulo - sp', 'sao paulo'),
('SP', 'sao paulo / sao paulo', 'sao paulo'),
('SP', 'sao sebastiao da grama/sp', 'sao sebastiao da grama'),
('SP', 'carapicuiba / sao paulo', 'carapicuiba'),
('SP', 'jacarei / sao paulo', 'jacarei'),
('SP', 'maua/sao paulo', 'maua'),
('SP', 'ribeirao preto / sao paulo', 'ribeirao preto'),
('SP', 'santo andre/sao paulo', 'santo andre'),
('SP', 'sbc/sp', 'sao bernardo do campo'),
('SP', 'sp / sp', 'sao paulo'),


-- Spelling corrections
('CE', 'juzeiro do norte', 'juazeiro do norte'),
('MG', 'belo horizont', 'belo horizonte'),
('PR', 'cascavael', 'cascavel'),
('PR', 'paincandu', 'paicandu'),
('PR', 'sao jose dos pinhas', 'sao jose dos pinhais'),
('SC', 'balenario camboriu', 'balneario camboriu'),
('SC', 'floranopolis', 'florianopolis'),
('SC', 'sao miguel d''oeste', 'sao miguel do oeste'),
('SP', 'garulhos', 'guarulhos'),
('SP', 'mogi das cruses', 'mogi das cruzes'),
('SP', 'ribeirao pretp', 'ribeirao preto'),
('SP', 'riberao preto', 'ribeirao preto'),
('SP', 'robeirao preto', 'ribeirao preto'),
('SP', 'sando andre', 'santo andre'),
('SP', 'sao bernardo do capo', 'sao bernardo do campo'),
('SP', 'sao jose do rio pret', 'sao jose do rio preto'),
('SP', 'sao paluo', 'sao paulo'),
('SP', 'sao paulop', 'sao paulo'),
('SP', 'sao pauo', 'sao paulo'),
('SP', 'tabao da serra', 'taboao da serra'),
('SP', 'portoferreira', 'porto ferreira'),
('SP', 'scao jose do rio pardo', 'sao jose do rio pardo');

CREATE OR REPLACE VIEW seller_locations_final AS
SELECT
    s.seller_id,
    s.seller_zip_code_prefix,
    s.seller_city AS original_city,
    LOWER(TRIM(s.seller_city)) AS standardised_city,

    COALESCE(
        m.corrected_city,
        LOWER(TRIM(s.seller_city))
    ) AS final_city,

    s.seller_state

FROM cleaned_sellers s

LEFT JOIN seller_city_mapping m
    ON s.seller_state = m.seller_state
    AND LOWER(TRIM(s.seller_city)) = m.original_city;


SELECT
    seller_state,
    original_city,
    final_city
FROM seller_locations_final
WHERE standardised_city <> final_city;

SELECT
    seller_state,
    final_city,
    COUNT(DISTINCT seller_id) AS seller_count,
    ROUND(
        COUNT(DISTINCT seller_id) * 100.0 /
        SUM(COUNT(DISTINCT seller_id)) OVER (PARTITION BY seller_state),
        2
    ) AS city_share_within_state
FROM seller_locations_final
GROUP BY seller_state, final_city
ORDER BY seller_state, seller_count DESC;

-- seller order analysis
WITH order_seller AS (
    SELECT
        seller_id,
        COUNT(DISTINCT order_id) AS volume,
        SUM(price) AS revenue,
        SUM(price) / COUNT(DISTINCT order_id)
            AS avg_revenue_per_order
    FROM cleaned_order_items
    GROUP BY seller_id
)
SELECT
    seller_id,
    volume,
    ROUND(revenue, 2) AS revenue,
    ROUND(avg_revenue_per_order, 2) AS avg_revenue_per_order,
    ROUND(
        revenue * 100.0 / SUM(revenue) OVER(),
        2
    ) AS revenue_contribution_pct
FROM order_seller
ORDER BY revenue DESC;

-- product category
-- distinct categories
SELECT 
    o.seller_id,
    COUNT(DISTINCT p.product_category_name) AS category_count
FROM cleaned_order_items o
JOIN cleaned_products p
USING (product_id)
GROUP BY o.seller_id
ORDER BY category_count DESC;

SELECT 
    o.seller_id,
    p.product_category_name,
    ct.product_category_name_english,
    COUNT(*) AS items_sold,
    SUM(o.price) AS revenue,
    ROUND(
        SUM(price) * 100.0 /
        (SELECT SUM(price)
         FROM cleaned_order_items),
        2
    ) AS revenue_contribution_pct
FROM cleaned_order_items o
JOIN cleaned_products p
USING (product_id)
JOIN cleaned_category_translation ct
USING (product_category_name) 
GROUP BY o.seller_id, p.product_category_name 
ORDER BY o.seller_id, items_sold DESC ;

-- Top 10 sellers by revenue
SELECT
    seller_id,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(price), 2) AS total_revenue
FROM cleaned_order_items
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;

-- by order
SELECT
    seller_id,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(price), 2) AS total_revenue
FROM cleaned_order_items
GROUP BY seller_id
ORDER BY total_items_sold DESC
LIMIT 10;

-- month trends 
SELECT
    oi.seller_id,
    YEAR(o.order_purchase_timestamp) AS year,
    MONTH(o.order_purchase_timestamp) AS month,
    MONTHNAME(o.order_purchase_timestamp) AS month_name,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM cleaned_order_items oi
JOIN cleaned_orders o
USING (order_id)
GROUP BY
    oi.seller_id,
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp),
    MONTHNAME(o.order_purchase_timestamp)
ORDER BY
    oi.seller_id,
    year,
    month;
 

WITH seller_revenue AS (
    SELECT
        seller_id,
        SUM(price) AS revenue
    FROM cleaned_order_items
    GROUP BY seller_id
),
seller_cumulative AS (
    SELECT
        seller_id,
        revenue,
        SUM(revenue) OVER (
            ORDER BY revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue,
        ROW_NUMBER() OVER (
            ORDER BY revenue DESC
        ) AS seller_rank
    FROM seller_revenue
),
final_result AS (
    SELECT
        *,
        ROUND(
            cumulative_revenue * 100.0 /
            SUM(revenue) OVER (),
            2
        ) AS cumulative_revenue_pct
    FROM seller_cumulative
)
SELECT *
FROM final_result
WHERE cumulative_revenue_pct >= 80
ORDER BY seller_rank
LIMIT 1;



-- DELIVERY ANALYSIS
SELECT
   COUNT(*) AS total_orders,
   SUM(
      CASE
        WHEN order_status = 'delivered'
        THEN 1
          ELSE 0
	  END) AS delivered,
   SUM(
      CASE
        WHEN order_status != 'delivered'
        THEN 1
          ELSE 0
	  END) AS not_delivered,
	ROUND(SUM(
      CASE
        WHEN order_status = 'delivered'
        THEN 1
          ELSE 0
	  END)*100.0  / COUNT(*), 2) AS delivery_success_pct,
      AVG(DATEDIFF(order_delivered_customer_date,order_purchase_timestamp)) AS avg_actual_delivery_days,
      AVG(DATEDIFF(order_estimated_delivery_date,order_purchase_timestamp)) AS avg_estimated_delivery_days
FROM cleaned_orders;

-- Early vs Late Delivery Analysis
SELECT
    COUNT(*) AS total_delivered_orders,
    SUM(
        CASE
            WHEN order_delivered_customer_date < order_estimated_delivery_date
            THEN 1 ELSE 0
        END
    ) AS early_deliveries,
    SUM(
        CASE
            WHEN order_delivered_customer_date = order_estimated_delivery_date
            THEN 1 ELSE 0
        END
    ) AS on_time_deliveries,
    SUM(
        CASE
            WHEN order_delivered_customer_date > order_estimated_delivery_date
            THEN 1 ELSE 0
        END
    ) AS late_deliveries,
    ROUND(
        SUM(
            CASE
                WHEN order_delivered_customer_date > order_estimated_delivery_date
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_pct
FROM cleaned_orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;

-- delay analysis
SELECT
    AVG(DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date)) AS avg_delay,
    MAX(DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date)) AS max_delay,
    MIN(DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date)) AS min_delay
FROM cleaned_orders
WHERE order_delivered_customer_date > order_estimated_delivery_date
   AND order_status = 'delivered';
   
SELECT
    SUM(CASE
        WHEN DATEDIFF(order_delivered_customer_date,
                      order_estimated_delivery_date) > 7
        THEN 1 ELSE 0
    END) AS delayed_over_7_days,
    SUM(CASE
        WHEN DATEDIFF(order_delivered_customer_date,
                      order_estimated_delivery_date) > 15
        THEN 1 ELSE 0
    END) AS delayed_over_15_days
FROM cleaned_orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date > order_estimated_delivery_date;

-- state
SELECT
   c.customer_state,
   COUNT(*) AS total_delivered_orders,
   AVG(DATEDIFF(o.order_delivered_customer_date,o.order_purchase_timestamp)) AS avg_ctual_delivery_days,
   AVG(DATEDIFF(o.order_estimated_delivery_date,o.order_purchase_timestamp)) AS avg_estimated_delivery_days,
   AVG(DATEDIFF(o.order_delivered_customer_date,o.order_estimated_delivery_date)) AS avg_actual_delays
FROM cleaned_customers c
JOIN cleaned_orders o
USING (customer_id)
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY avg_actual_delays DESC;

SELECT
   c.customer_state,
   COUNT(*) AS total_delivered_orders,
   SUM(CASE 
         WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
            THEN 1 ELSE 0
		END) AS on_or_early_delivery,
   SUM(CASE 
         WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 1 ELSE 0
		END) AS late_delivery,
	ROUND(SUM(CASE 
         WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
            THEN 1 ELSE 0
		END)*100 / COUNT(*) , 2) AS on_time_pct
FROM cleaned_customers c
JOIN cleaned_orders o
USING (customer_id)
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY on_time_pct DESC;

-- purchase day
SELECT 
    DAYNAME(order_purchase_timestamp) AS weekday,
    COUNT(*) AS orders,
    ROUND(AVG(DATEDIFF(order_delivered_customer_date,order_purchase_timestamp)),2) AS avg_actual_delivery_days,
    ROUND(AVG(DATEDIFF(order_estimated_delivery_date,order_purchase_timestamp)),2) AS avg_estimated_delivery_days
FROM cleaned_orders
WHERE order_status = 'delivered'
GROUP BY weekday
ORDER BY FIELD(weekday,'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday');

-- monthly performance
SELECT 
   YEAR(order_purchase_timestamp) AS year,
   MONTH(order_purchase_timestamp) AS month,
   MONTHNAME(order_purchase_timestamp) AS monthname,
   COUNT(*) AS total_delivered_orders,
   ROUND(AVG(DATEDIFF(order_delivered_customer_date,order_purchase_timestamp)),2) AS avg_actual_delivery_days,
   ROUND(AVG(DATEDIFF(order_delivered_customer_date,order_estimated_delivery_date)),2) AS avg_delays
FROM cleaned_orders
WHERE order_status = 'delivered'
GROUP BY year, month, monthname
ORDER BY year, month;

-- freight value
SELECT 
	  CASE WHEN oi.freight_value < 20 THEN 'low'
           WHEN oi.freight_value <= 50 THEN 'medium'
           ELSE 'high'
	  END AS category,
      COUNT(DISTINCT order_id) AS orders,
      ROUND(AVG(DATEDIFF(o.order_delivered_customer_date,o.order_purchase_timestamp)),2) AS avg_delivery
FROM cleaned_orders o
JOIN cleaned_order_items oi
USING (order_id)
WHERE order_status = 'delivered'
GROUP BY category
ORDER BY avg_delivery;

   
   