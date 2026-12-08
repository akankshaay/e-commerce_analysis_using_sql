DROP DATABASE IF EXISTS ecommerce_analytics;
CREATE DATABASE ecommerce_analytics;

USE ecommerce_analytics;

-- creating tables
CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

-- multiple records can have same zip code, no PK
CREATE TABLE geolocation (
    geolocation_zip_code_prefix INT,
    geolocation_lat DECIMAL(12,8),
    geolocation_lng DECIMAL(12,8),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);

-- a single order_id can order multiple products, hence composite key
CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(12,2),
    freight_value DECIMAL(12,2),

    PRIMARY KEY (order_id, order_item_id),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id),

    FOREIGN KEY (seller_id)
        REFERENCES sellers(seller_id)
);

CREATE TABLE payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(12,2),

    PRIMARY KEY (order_id, payment_sequential),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);

CREATE TABLE reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME,

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);

CREATE TABLE category_translation (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);

-- importing csv
SHOW GLOBAL VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/Users/iccha/OneDrive/Documents/Desktop/e-commerce analysis/datasets/olist_customers_dataset.csv'
INTO TABLE ecommerce_analytics.customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(   customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
);

SELECT * 
FROM customers
LIMIT 10;

SELECT COUNT(*) AS total_customers
FROM customers;


LOAD DATA LOCAL INFILE 'C:/Users/iccha/OneDrive/Documents/Desktop/e-commerce analysis/datasets/olist_orders_dataset.csv'
INTO TABLE ecommerce_analytics.orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    customer_id,
    order_status,
    @purchase_date,
    @approved_date,
    @carrier_date,
    @customer_date,
    @estimated_date
)
SET
    order_purchase_timestamp = NULLIF(@purchase_date, ''),
    order_approved_at = NULLIF(@approved_date, ''),
    order_delivered_carrier_date = NULLIF(@carrier_date, ''),
    order_delivered_customer_date = NULLIF(@customer_date, ''),
    order_estimated_delivery_date = NULLIF(@estimated_date, '');


LOAD DATA LOCAL INFILE 'C:/Users/iccha/OneDrive/Documents/Desktop/e-commerce analysis/datasets/olist_products_dataset.csv'
INTO TABLE ecommerce_analytics.products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    product_id,
    product_category_name,
    @name_length,
    @description_length,
    @photos_qty,
    @weight,
    @length,
    @height,
    @width
)
SET
    product_name_length = NULLIF(@name_length, ''),
    product_description_length = NULLIF(@description_length, ''),
    product_photos_qty = NULLIF(@photos_qty, ''),
    product_weight_g = NULLIF(@weight, ''),
    product_length_cm = NULLIF(@length, ''),
    product_height_cm = NULLIF(@height, ''),
    product_width_cm = NULLIF(@width, '');


LOAD DATA LOCAL INFILE 'C:/Users/iccha/OneDrive/Documents/Desktop/e-commerce analysis/datasets/olist_sellers_dataset.csv'
INTO TABLE ecommerce_analytics.sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
);


LOAD DATA LOCAL INFILE 'C:/Users/iccha/OneDrive/Documents/Desktop/e-commerce analysis/datasets/olist_order_items_dataset.csv'
INTO TABLE ecommerce_analytics.order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
);


LOAD DATA LOCAL INFILE 'C:/Users/iccha/OneDrive/Documents/Desktop/e-commerce analysis/datasets/olist_order_payments_dataset.csv'
INTO TABLE ecommerce_analytics.payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
);


LOAD DATA LOCAL INFILE 'C:/Users/iccha/OneDrive/Documents/Desktop/e-commerce analysis/datasets/olist_order_reviews_dataset.csv'
INTO TABLE ecommerce_analytics.reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    @creation_date,
    @answer_date
)
SET
    review_creation_date = NULLIF(TRIM(TRAILING '\r' FROM @creation_date), ''),
    review_answer_timestamp = NULLIF(TRIM(TRAILING '\r' FROM @answer_date), '');


ALTER TABLE ecommerce_analytics.geolocation
MODIFY geolocation_lat DECIMAL(23,20),
MODIFY geolocation_lng DECIMAL(23,20);

LOAD DATA LOCAL INFILE 'C:/Users/iccha/OneDrive/Documents/Desktop/e-commerce analysis/datasets/olist_geolocation_dataset.csv'
INTO TABLE ecommerce_analytics.geolocation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    geolocation_zip_code_prefix,
    @latitude,
    @longitude,
    geolocation_city,
    @state
)
SET
    geolocation_lat = NULLIF(@latitude, ''),
    geolocation_lng = NULLIF(@longitude, ''),
    geolocation_state = TRIM(TRAILING '\r' FROM @state);
    

LOAD DATA LOCAL INFILE 'C:/Users/iccha/OneDrive/Documents/Desktop/e-commerce analysis/datasets/product_category_name_translation.csv'
INTO TABLE ecommerce_analytics.category_translation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    product_category_name,
    product_category_name_english
);


