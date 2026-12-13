# End-to-End E-Commerce Revenue, Logistics & Retention Analytics (Olist Brazil)

[![Python](https://img.shields.io/badge/Python-Pandas%20%7C%20EDA-blue?logo=python)](data_pipeline/)
[![SQL Server](https://img.shields.io/badge/SQL%20Server-Star%20Schema%20%7C%20T--SQL-CC2927?logo=microsoftsqlserver)](sql/)
[![Power BI](https://img.shields.io/badge/Power%20BI-27%20DAX%20Measures%20%7C%205--Page%20Dashboard-F2C811?logo=powerbi)](powerbi/)

An end-to-end business intelligence, data warehousing, and root-cause analytics project analyzing **99,441 orders**, **93,358 unique customers**, and **3,095 active sellers** across the Olist Brazilian e-commerce marketplace.

---

## Executive Summary & Core Findings

While Olist achieved strong top-line growth—peaking during Black Friday—deep-dive cohort, logistics, and SQL root-cause diagnostics uncovered four critical business risks:

| Business Pillar | Key Metric / Finding | Strategic Implication |
| :--- | :--- | :--- |
| **Revenue & Seasonality** | **R$ 15.42M** Realized GMV; **Nov 2017 peak (R$ 1.18M, +55% MoM)**; Top 10 categories drive **62.4%** of revenue | High reliance on Q4 promotional spikes and bulky home categories (`bed_bath_table` at **3.92** rating) |
| **Logistics Bottlenecks** | **12.56 days** avg delivery; **74.3% (9.33 days)** spent in carrier transit; **8.11%** late delivery rate | Late deliveries collapse ratings from **4.29 to 2.57** and spike 1-star complaints nearly **7x (6.52% → 45.14%)** |
| **Retention & Churn** | **97.0%** one-time buyer churn (**90,557** vs. **2,801** repeat buyers); **~66%** of repeat orders occur within **0–60 days** | SQL hypothesis testing proved **81,000+ satisfied one-time buyers** still churned due to missing post-purchase engagement |
| **Customer LTV & RFM** | Repeat buyers (**3.0%**) generate **5.60% (R$ 864.4K)** of GMV at **~2x LTV (R$ 308.6 vs. R$ 160.8)** | **5,434 Recent High-Spenders** (AOV **R$ 432.02**, **R$ 2.35M** revenue) offer the highest ROI for 2nd-order retention campaigns |
| **Seller & Category Risk** | **3,095** active sellers (**>60%** concentrated in São Paulo); `office_furniture` hits **17.07%** 1-star rate | Targeted SLA enforcement on high-volume watchlist sellers (`≥100` orders, `<3.8` rating) addresses core quality complaints |

---

## Architecture & Tech Stack

1. **Data Cleaning & Exploratory Analysis (`Python`):**
   - Handled missing timestamps, standardized multi-table relational keys (`orders`, `order_items`, `customers`, `products`, `sellers`, `reviews`, `payments`), and resolved Portuguese-to-English category mappings.
2. **Dimensional Modeling & Hypothesis Testing (`SQL Server / T-SQL`):**
   - Engineered a **Star Schema** (`fact_orders`, `fact_order_items`, `dim_customers`, `dim_products`, `dim_sellers`, `Dim_Date`) in SQL Server Management Studio (SSMS).
   - Built SQL views/queries for monthly cohort retention matrices, RFM customer segmentation, and statistical root-cause churn testing.
3. **Executive BI & Storytelling (`Power BI & DAX`):**
   - Authored **27 custom DAX measures** covering realized GMV, fulfillment stage durations, SLA delivery impact, repeat buyer LTV multipliers, and conditional seller risk flags across a **5-page interactive dashboard**.

---

## Dashboard Walkthrough & Business Storytelling

### 1. Sales & Revenue Performance
![Sales & Revenue Performance](assets/page1_sales_revenue.png)
- **Seasonality & Black Friday Surge:** Tracks **R$ 15.42M** in realized GMV across **96.5K** delivered orders (**R$ 159.85 AOV**, **16.63% freight-to-price ratio**), highlighting the **November 2017 Black Friday peak (R$ 1.18M)**.
- **Category Concentration vs. Satisfaction Risk:** Just **10 of 74 categories generate 62.4%** of revenue (`health_beauty` R$ 1.23M, `watches_gifts` R$ 1.17M, `bed_bath_table` R$ 1.02M), but scatter-plot risk analysis flags `bed_bath_table` (**3.92**) and `furniture_decor` (**3.95**) below the 4.0 satisfaction threshold.

---

### 2. Delivery & Operational Performance
![Delivery & Operational Performance](assets/page2_delivery_operations.png)
- **Order Pipeline Bottleneck:** Decomposes the **12.56-day** average delivery cycle into payment approval (**0.43 days / 3.4%**), seller handling (**2.80 days / 22.3%**), and **3PL carrier transit (9.33 days / 74.3%)**.
- **SLA Impact on Customer Ratings:** Demonstrates an inverse cross-over—on-time orders average **4.29 stars** (**6.52%** 1-star rate), whereas late orders drop to **2.57 stars** (**45.14%** 1-star rate).
- **Regional Disparities:** Northern/Northeastern states (`AL` at **23.9% late**, `MA` at **19.7% late**) face severe transit delays, while `RJ` (**13.5% late across 12,350 orders**) represents the highest-volume logistics risk.

---

### 3. Customer Retention & Cohorts
![Customer Retention & Cohorts](assets/page3_retention_cohorts.png)
- **Leaky Bucket Reality:** **97.0% (90,557)** of customers never place a second order; early 2017 cohorts retained best (`Jan 2017` at **7.25%**), while Black Friday volume (`Nov 2017`, `7,060` buyers) yielded only **3.16%** repeat retention.
- **60-Day Critical Retention Window:** Cohort decay analysis shows **~66% of all repeat orders occur within 0 to 2 months** of the first purchase (`Month 0: 1,284`, `Month 1: 471`, `Month 2: 293`).

#### Root-Cause Hypothesis Test: *Do Customers Churn Because of Bad Deliveries?*
Running a T-SQL diagnostic comparing delivery and review metrics across buyer segments disproved the assumption that churn is purely driven by logistics failures:

| Buyer Segment | Total Delivered Orders | Late Delivery Rate | Avg Review Score | 1-Star Complaint Rate |
| :--- | :---: | :---: | :---: | :---: |
| **One-Time Buyers** | 90,557 | 8.19% | 4.15 | 9.73% |
| **Repeat Buyers** | 5,921 | 6.98% | 4.22 | 8.44% |

- **Key Takeaway:** While repeat buyers experienced slightly better delivery reliability (`6.98%` vs. `8.19%` late), over **81,000 one-time buyers** received their orders on time and rated Olist **4+ stars** yet still churned—proving that churn is primarily caused by **missing post-purchase remarketing and loyalty incentives**.

---

### 4. Customer Value & RFM Segments
![Customer Value & RFM Segments](assets/page4_customer_rfm_value.png)
- **Repeat Buyer Multiplier:** Repeat customers (**3.0%** of the user base) generate **5.60% (R$ 864.36K)** of revenue with nearly **2x higher LTV (R$ 308.6 vs. R$ 160.8)**, led by **VIP Repeat Champions** (`952` customers at **R$ 571.50 LTV**).
- **Priority #1 Retention Target:** **5,434 Recent High-Spenders** (AOV **R$ 432.02**, **R$ 2.35M** revenue) out-earn `20,867` Recent Standard Buyers (`R$ 1.97M`) with one-fourth the headcount—making them the highest-ROI target for immediate second-order vouchers.

---

### 5. Seller & Category Quality Risk
![Seller & Category Quality Risk](assets/page5_seller_category_risk.png)
- **High-Volume Category Quality Risk:** Filtering for major categories (`≥500 items sold`) reveals that bulky goods—led by **`office_furniture` (17.07% 1-star rate)**, **`bed_bath_table` (11.79%)**, and **`furniture_decor` (11.35%)**—suffer highest dissatisfaction due to multi-box shipping and transit damage.
- **Seller Geographic Concentration & Watchlist:** Over **60% of active sellers (1,849 of 3,095)** operate out of São Paulo (`SP`). Isolating high-volume underperforming sellers (`≥100` orders, `<3.80` rating) identifies a small group of SP-heavy sellers with late delivery rates up to **19.5%** and ratings as low as **2.80**.

---

## Actionable Business Recommendations

1. **Launch a 60-Day Automated Retention Flow:** Target the **5,434 Recent High-Spenders** with personalized cross-sell recommendations and second-order vouchers within **30–60 days** of delivery before purchase intent decays.
2. **Enforce Targeted Seller SLA Audits:** Audit the top high-volume watchlist sellers (`≥100` orders, `<3.8` rating) for packaging standards and dispatch SLAs rather than imposing marketplace-wide penalties.
3. **Decentralize Fulfillment & Renegotiate 3PL Linehaul:** Establish regional fulfillment hubs outside São Paulo to cut transit bottlenecks for high-volume `RJ` and underserved Northeast (`AL`, `MA`, `CE`) buyers.

---

## Documentation & Case Study PDFs
- [Executive Analytics Case Study (PDF)](docs/Olist_Ecommerce_Analytics_Case_Study.pdf)
- [Visual Storytelling & Chart-by-Chart Guide (PDF)](docs/Olist_Dashboard_Visual_Storytelling_Guide.pdf)
