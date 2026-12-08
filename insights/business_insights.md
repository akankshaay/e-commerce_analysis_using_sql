# Business Insights & Recommendations

## Brazilian E-Commerce Public Dataset (Olist)

## Project Overview

This project analyses the Olist Brazilian E-Commerce dataset using MySQL to evaluate business performance across sales, customers, products, sellers, delivery operations, and customer satisfaction.

SQL queries, aggregations, views, CTEs, and window functions were used to identify business trends and generate actionable insights.

---

# 1. Sales and Revenue Analysis

### Key Findings

- Total orders: **99,441**
- Product revenue: **R$13,591,643.70**
- Freight value: **R$2,251,909.54**
- Total order value including freight: **R$15,843,553.24**
- Average Order Value (AOV): **R$160.58**
- Average items per order: **1.14**
- Highest monthly revenue: **November 2017 – R$1,010,271.37**
- Highest-revenue purchase date: **24 November 2017 – R$152,653.74**

### Payment Method Performance

| Payment Method | Transactions |   Payment Value | Contribution |
| -------------- | -----------: | --------------: | -----------: |
| Credit Card    |       76,795 | R$12,542,084.19 |       78.34% |
| Boleto         |       19,784 |  R$2,869,361.27 |       17.92% |
| Voucher        |        5,775 |    R$379,436.87 |        2.37% |
| Debit Card     |        1,529 |    R$217,989.79 |        1.36% |

### Business Insights

- Credit cards dominate payment activity, contributing over 78% of total payment value.
- November 2017 recorded the strongest monthly revenue, with 24 November being the highest-revenue purchase date.
- Most orders fall within the low-value segment, while medium-value orders contribute a meaningful share of revenue.
- Pareto analysis showed that approximately **48,447 orders (49.10%)** accounted for 80% of order value.

### Recommendations

- Monitor revenue, AOV, and order growth together.
- Explore product bundles and cross-selling to increase order value.
- Investigate high-revenue dates alongside promotional activities.
- Maintain a smooth credit-card payment experience while supporting alternative payment methods.

---

# 2. Customer Analysis

### Key Findings

- Unique customers: **96,096**
- One-time customers: **93,099 (96.88%)**
- Repeat customers: **2,997 (3.12%)**
- Average orders per customer: **1.0348**
- Highest orders by one customer: **17**
- Longest observed customer purchase interval: **633 days**

### Business Insights

- The customer base is heavily dominated by one-time purchasers.
- Only 3.12% of customers made repeat purchases, highlighting customer retention as an important opportunity.
- Customer revenue analysis showed differences in spending patterns, while no single customer contributed a significant share of overall revenue.
- Cohort and acquisition analysis provide additional ways to understand customer return behaviour over time.

### Recommendations

- Improve post-purchase engagement to encourage repeat purchases.
- Identify product categories associated with repeat customers.
- Compare customer cohorts to understand retention patterns.
- Analyse purchasing behaviour among higher-value customers.

---

# 3. Product Analysis

### Key Findings

- Total product categories: **74**
- Largest catalogue category: **Bed, Bath & Table – 3,029 products (9.19%)**
- Second-largest catalogue category: **Sports & Leisure – 2,867 products (8.70%)**

### Top Revenue-Contributing Categories

| Product Category        |        Revenue | Contribution |
| ----------------------- | -------------: | -----------: |
| Health & Beauty         | R$1,258,681.34 |        9.38% |
| Watches & Gifts         | R$1,205,005.68 |        8.98% |
| Bed, Bath & Table       | R$1,036,988.68 |        7.73% |
| Sports & Leisure        |   R$988,048.97 |        7.37% |
| Computers & Accessories |   R$911,954.32 |        6.80% |

### Product Demand and Pricing

- Bed, Bath & Table recorded the highest sales volume with **11,115 items sold**.
- Health & Beauty recorded **9,670 items sold**.
- Sports & Leisure recorded **8,641 items sold**.
- Average selling price varied significantly, from **R$130.16** in Health & Beauty to **R$1,098.34** in Computers.

### Business Insights

- The largest catalogue category is not necessarily the highest revenue-generating category.
- Health & Beauty generated the highest category revenue, while Bed, Bath & Table recorded the highest item volume.
- Categories differ in sales volume, average selling price, and freight contribution.
- Product descriptions and photo information provide additional indicators of catalogue quality.

### Recommendations

- Evaluate catalogue size, sales volume, and revenue together.
- Identify high-demand categories for inventory planning.
- Review pricing and freight patterns across product categories.
- Maintain complete product descriptions and images.

---

# 4. Seller Analysis

### Seller Geographic Distribution

| State                  | Sellers | Contribution |
| ---------------------- | ------: | -----------: |
| São Paulo (SP)         |   1,849 |       59.74% |
| Paraná (PR)            |     349 |       11.28% |
| Minas Gerais (MG)      |     244 |        7.88% |
| Santa Catarina (SC)    |     190 |        6.14% |
| Rio de Janeiro (RJ)    |     171 |        5.53% |
| Rio Grande do Sul (RS) |     129 |        4.17% |

### Key Findings

- The highest-revenue seller generated **R$229,472.63**.
- The highest item volume recorded by a seller was **2,033 items**.
- Another high-performing seller recorded 1,987 items and generated **R$200,472.92**.
- Approximately **544 sellers (80.02% of seller revenue)** accounted for 80% of total seller revenue.
- Seller city names were standardised using a mapping table to improve geographical reporting.

### Business Insights

- The seller network is heavily concentrated in São Paulo.
- Seller performance differs when measured by revenue and item volume.
- A relatively small group of sellers contributes a substantial share of total seller revenue.

### Recommendations

- Monitor seller revenue, item volume, and average item value.
- Identify high-contributing sellers and their product mix.
- Evaluate seller distribution across regions.
- Maintain standardised seller-location data for reliable geographical analysis.

---

# 5. Delivery and Logistics Analysis

### Overall Delivery Performance

| Metric                          |     Result |
| ------------------------------- | ---------: |
| Total Orders                    |     99,441 |
| Delivered Orders                |     96,478 |
| Orders Not Marked Delivered     |      2,963 |
| Delivery Success Rate           |     97.02% |
| Average Actual Delivery Time    | 12.50 days |
| Average Estimated Delivery Time | 24.40 days |

### Early and Late Deliveries

Among 96,470 delivered orders with both delivery dates available:

| Delivery Category         | Orders |
| ------------------------- | -----: |
| Early                     | 88,644 |
| Exactly on Estimated Date |      0 |
| Late                      |  7,826 |

- Late delivery percentage: **8.11%**
- Average delay among late orders: **8.87 days**
- Maximum observed delay: **188 days**
- Orders delayed by more than 7 days: **2,862**
- Orders delayed by more than 15 days: **1,225**

### Business Insights

- Most eligible delivered orders arrived before their estimated delivery dates.
- A smaller group experienced significant delivery delays.
- Delivery performance varies across customer states, making regional analysis important.
- Freight value and delivery duration provide complementary measures for evaluating logistics performance.

### Recommendations

- Investigate late deliveries, especially cases delayed by more than 7 or 15 days.
- Monitor delivery performance across customer states.
- Review recurring causes of long delivery times.
- Evaluate freight charges alongside delivery duration.

---

# 6. Customer Satisfaction Analysis

### Overall Review Performance

- Distinct review IDs: **98,410**
- Average review score: **4.09 / 5**
- Five-star reviews: **57.78%**
- One-star reviews: **11.51%**

### Delivery and Customer Satisfaction

| Delivery Category | Reviews | Average Score |
| ----------------- | ------: | ------------: |
| Early Delivery    |  88,653 |          4.29 |
| Late Delivery     |   7,708 |          2.57 |

### Payment Method and Satisfaction

| Payment Method | Average Review Score |
| -------------- | -------------------: |
| Debit Card     |                 4.17 |
| Credit Card    |                 4.09 |
| Boleto         |                 4.09 |
| Voucher        |                 4.02 |

### Higher-Rated Product Categories

| Product Category         | Reviews | Average Score |
| ------------------------ | ------: | ------------: |
| Books - General Interest |     549 |          4.45 |
| Construction Tools       |      99 |          4.44 |
| Books - Imported         |      60 |          4.40 |
| Books - Technical        |     266 |          4.37 |
| Luggage Accessories      |   1,088 |          4.32 |

### Business Insights

- Overall customer feedback was positive, with an average score of 4.09.
- Early deliveries were associated with a higher average review score than late deliveries.
- Payment-method review scores were relatively close.
- Customer satisfaction varied across product categories.

### Recommendations

- Prioritise improvements in delivery reliability.
- Monitor low review scores and identify recurring customer concerns.
- Compare customer feedback across product categories.
- Evaluate review scores alongside delivery and product performance.

---

# 7. Overall Business Recommendations

The combined analysis highlights six important areas for business improvement:

1. **Customer Retention:** Encourage repeat purchases through post-purchase engagement and customer retention strategies.
2. **Revenue Growth:** Monitor revenue trends, AOV, and order value distribution.
3. **Product Strategy:** Evaluate categories using sales volume, pricing, and revenue contribution.
4. **Seller Performance:** Track seller contribution and geographical distribution.
5. **Delivery Efficiency:** Investigate late deliveries and regional logistics performance.
6. **Customer Experience:** Use review patterns to identify opportunities to improve delivery and product experience.

---

# 8. Conclusion

The Olist analysis provides a multi-dimensional understanding of e-commerce performance using SQL.

The findings highlight the dominance of credit-card payments, a high proportion of one-time customers, differences in product category performance, seller revenue concentration, and the association between delivery timing and customer satisfaction.

By combining sales, customer, product, seller, logistics, and review analysis, the project demonstrates how SQL can transform raw e-commerce data into meaningful business insights and actionable recommendations.

---

_Analysis performed using MySQL. Findings are based on the SQL queries and results included in this project._
