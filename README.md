# Brazilian E-Commerce Data Analysis Using SQL

An end-to-end SQL analytics project using the Brazilian E-Commerce Public Dataset by Olist. The project explores sales performance, customer behaviour, product performance, seller contribution, delivery operations and customer satisfaction to generate meaningful business insights.

## Project Overview

The objective of this project is to analyse e-commerce data using SQL and identify business patterns, trends and opportunities for improvement.

The project covers data cleaning, data quality checks, exploratory data analysis, advanced SQL techniques and business recommendations.

## Dataset

- **Dataset:** Brazilian E-Commerce Public Dataset by Olist
- **Source:** [Kaggle - Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Time Period:** September 2016 – October 2018
- **Total Orders:** 99,441
- **Database:** MySQL
- **Schema:** ecommerce_analytics

The dataset contains information about orders, customers, products, sellers, payments, reviews and geolocation.

The original dataset is not included in this repository.

## Tools and Technologies

- MySQL
- MySQL Workbench
- SQL
- Git and GitHub

## Repository Structure

```text
e-commerce-analysis/
│
├── datasets/                                # Local dataset files (not uploaded)
├── sql/                                     # SQL analysis scripts
│   ├── 01_database_setup.sql
│   ├── 02_data_exploration.sql
│   ├── 03_data_cleaning.sql
│   ├── 04_sales_and_revenue_analysis.sql
│   ├── 05_customer_and_product_analysis.sql
│   ├── 06_seller_delivery_analysis.sql
│   └── 07_customer_satisfaction.sql
├── insights/
│   └── business_insights.md                 # Business findings and recommendations
├── .gitignore
└── README.md
```

## Project Workflow

### 1. Data Cleaning and Preparation

- Imported the original CSV datasets into MySQL.
- Examined table structures and data types.
- Identified missing values and duplicate records.
- Checked invalid values and data quality issues.
- Validated relationships between tables.
- Created cleaned tables for analysis.

### 2. Exploratory Data Analysis

The project analyses six major business areas:

| Analysis Area         | Key Focus                                                                               |
| --------------------- | --------------------------------------------------------------------------------------- |
| Sales and Revenue     | Revenue trends, average order value, monthly performance, payments and order status     |
| Customer Analysis     | Repeat customers, customer revenue, customer lifespan and cohort analysis               |
| Product Analysis      | Category performance, revenue contribution, average selling price and catalogue quality |
| Seller Analysis       | Seller distribution, revenue contribution and order volume                              |
| Delivery Analysis     | Delivery performance, delivery delays and state-level analysis                          |
| Customer Satisfaction | Review scores, delivery experience and payment-method comparisons                       |

### 3. Advanced SQL

The project uses:

- Common Table Expressions (CTEs)
- Window Functions
- Subqueries
- Joins
- Aggregate Functions
- Date Functions
- Conditional Aggregation
- Views
- Ranking Functions

## Key Business Findings

- Analysed 99,441 orders with approximately R$13.59 million in product revenue.
- Average order value, including freight, was approximately R$160.58.
- Approximately 96.88% of unique customers placed only one order.
- Health & Beauty, Watches & Gifts and Bed Bath & Table were among the leading categories by revenue.
- Seller revenue was concentrated among a relatively small group of sellers.
- Approximately 97.02% of orders were delivered.
- The average customer review score was 4.09 out of 5.
- Delivery performance showed a notable relationship with customer review scores.

## Business Recommendations

Based on the analysis, the following opportunities could help improve business performance:

1. **Customer Retention:** Encourage repeat purchases through targeted customer engagement strategies.
2. **Delivery Optimisation:** Investigate delivery delays and identify opportunities to improve logistics performance.
3. **Product Strategy:** Use category-level revenue and demand trends to support inventory planning.
4. **Seller Performance:** Monitor seller contribution and delivery performance to identify improvement opportunities.
5. **Customer Experience:** Investigate low review scores and address factors affecting customer satisfaction.

For detailed findings and recommendations, refer to [Business Insights](insights/business_insights.md).

## Author

**Akanksha Yadav**

---

[GitHub Profile](https://github.com/akankshaay)
