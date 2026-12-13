USE [Olist Brazilian E-commerce];
GO

-- 1. Make all remaining ID columns NOT NULL with matching NVARCHAR(50) type
ALTER TABLE dbo.dim_products ALTER COLUMN product_id NVARCHAR(50) NOT NULL;
ALTER TABLE dbo.dim_sellers ALTER COLUMN seller_id NVARCHAR(50) NOT NULL;
ALTER TABLE dbo.fact_orders ALTER COLUMN order_id NVARCHAR(50) NOT NULL;

ALTER TABLE dbo.fact_order_items ALTER COLUMN order_id NVARCHAR(50) NOT NULL;
ALTER TABLE dbo.fact_order_items ALTER COLUMN order_item_id INT NOT NULL;
ALTER TABLE dbo.fact_order_items ALTER COLUMN product_id NVARCHAR(50) NOT NULL;
ALTER TABLE dbo.fact_order_items ALTER COLUMN seller_id NVARCHAR(50) NOT NULL;
GO

-- 2. Add Primary Keys to the remaining 4 tables
ALTER TABLE dbo.dim_products ADD CONSTRAINT PK_dim_products PRIMARY KEY (product_id);
ALTER TABLE dbo.dim_sellers ADD CONSTRAINT PK_dim_sellers PRIMARY KEY (seller_id);
ALTER TABLE dbo.fact_orders ADD CONSTRAINT PK_fact_orders PRIMARY KEY (order_id);
ALTER TABLE dbo.fact_order_items ADD CONSTRAINT PK_fact_order_items PRIMARY KEY (order_id, order_item_id);
GO

-- 3. Add the 3 Foreign Keys connecting fact_order_items
ALTER TABLE dbo.fact_order_items
ADD CONSTRAINT FK_items_orders FOREIGN KEY (order_id) REFERENCES dbo.fact_orders(order_id);

ALTER TABLE dbo.fact_order_items
ADD CONSTRAINT FK_items_products FOREIGN KEY (product_id) REFERENCES dbo.dim_products(product_id);

ALTER TABLE dbo.fact_order_items
ADD CONSTRAINT FK_items_sellers FOREIGN KEY (seller_id) REFERENCES dbo.dim_sellers(seller_id);
GO

USE [Olist Brazilian E-commerce];
GO

-- 1. Pehle dim_customers ki purani PK hatayein taake type NVARCHAR(50) ho sake
ALTER TABLE dbo.dim_customers DROP CONSTRAINT PK_dim_customers;
GO

-- 2. Dono tables ke customer_id ko exact NVARCHAR(50) NOT NULL karein
ALTER TABLE dbo.dim_customers ALTER COLUMN customer_id NVARCHAR(50) NOT NULL;
ALTER TABLE dbo.fact_orders ALTER COLUMN customer_id NVARCHAR(50) NOT NULL;
GO

-- 3. Wapas Primary Key aur Foreign Key lagayein
ALTER TABLE dbo.dim_customers ADD CONSTRAINT PK_dim_customers PRIMARY KEY (customer_id);
GO

ALTER TABLE dbo.fact_orders 
ADD CONSTRAINT FK_orders_customers FOREIGN KEY (customer_id) REFERENCES dbo.dim_customers(customer_id);
GO

--------remaning EDA---------------------
USE [Olist Brazilian E-commerce];
GO

-- 1. Problem 3 Gap: Kaunsa Order Stage Sabse Zyada Time Leta Hai?
SELECT 
    ROUND(AVG(DATEDIFF(HOUR, order_purchase_timestamp, order_approved_at) / 24.0), 2) AS avg_approval_days,
    ROUND(AVG(DATEDIFF(HOUR, order_approved_at, order_delivered_carrier_date) / 24.0), 2) AS avg_seller_handling_days,
    ROUND(AVG(DATEDIFF(HOUR, order_delivered_carrier_date, order_delivered_customer_date) / 24.0), 2) AS avg_carrier_transit_days
FROM dbo.fact_orders
WHERE order_status = 'delivered'
  AND order_approved_at IS NOT NULL
  AND order_delivered_carrier_date IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL;
GO

-- 2. Problem 1 Gap: Repeat Buyers Kitne Mahine Baad Wapas Aate Hain (Inter-Purchase Gap)?
WITH OrderedPurchases AS (
    SELECT 
        c.customer_unique_id,
        o.order_purchase_timestamp,
        LAG(o.order_purchase_timestamp) OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS prev_order_date
    FROM dbo.fact_orders o
    JOIN dbo.dim_customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT 
    DATEDIFF(MONTH, prev_order_date, order_purchase_timestamp) AS months_between_orders,
    COUNT(*) AS repeat_order_count
FROM OrderedPurchases
WHERE prev_order_date IS NOT NULL
GROUP BY DATEDIFF(MONTH, prev_order_date, order_purchase_timestamp)
ORDER BY months_between_orders;
GO

-- 3. Problem 5 Gap: Top 10 Sellers by Revenue & Unka Late Delivery Rate
SELECT TOP 10
    oi.seller_id,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(CAST(o.review_score AS FLOAT)), 2) AS avg_rating,
    ROUND(SUM(CASE WHEN o.delivery_delay_days > 0 THEN 1.0 ELSE 0.0 END) / COUNT(DISTINCT oi.order_id) * 100, 2) AS late_delivery_pct
FROM dbo.fact_order_items oi
JOIN dbo.fact_orders o ON oi.order_id = o.order_id
JOIN dbo.dim_sellers s ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id, s.seller_state
ORDER BY total_revenue DESC;
GO

-------------------------------------------------------------------

USE [Olist Brazilian E-commerce];
GO

-- A. Top 6 Months of Repeat Purchases (Month 0 to Month 5)
WITH OrderedPurchases AS (
    SELECT 
        c.customer_unique_id,
        o.order_purchase_timestamp,
        LAG(o.order_purchase_timestamp) OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS prev_order_date
    FROM dbo.fact_orders o
    JOIN dbo.dim_customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT TOP 6
    DATEDIFF(MONTH, prev_order_date, order_purchase_timestamp) AS months_between_orders,
    COUNT(*) AS repeat_order_count
FROM OrderedPurchases
WHERE prev_order_date IS NOT NULL
GROUP BY DATEDIFF(MONTH, prev_order_date, order_purchase_timestamp)
ORDER BY months_between_orders ASC;
GO

-- B. Problem 5: Top 10 Sellers by Revenue & Their Late Delivery Rate
SELECT TOP 10
    oi.seller_id,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(CAST(o.review_score AS FLOAT)), 2) AS avg_rating,
    ROUND(SUM(CASE WHEN o.delivery_delay_days > 0 THEN 1.0 ELSE 0.0 END) / COUNT(DISTINCT oi.order_id) * 100, 2) AS late_delivery_pct
FROM dbo.fact_order_items oi
JOIN dbo.fact_orders o ON oi.order_id = o.order_id
JOIN dbo.dim_sellers s ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id, s.seller_state
ORDER BY total_revenue DESC;
GO

------------------------------------------------------------------------------------------------


WITH CustomerType AS (
    SELECT 
        c.customer_unique_id,
        CASE 
            WHEN COUNT(DISTINCT o.order_id) > 1 THEN 'Repeat Buyer'
            ELSE 'One-Time Buyer'
        END AS buyer_segment
    FROM dim_customers c
    JOIN fact_orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT 
    ct.buyer_segment,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(100.0 * SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_delivery_pct,
    ROUND(AVG(CAST(o.review_score AS FLOAT)), 2) AS avg_review_score,
    ROUND(100.0 * SUM(CASE WHEN o.review_score = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS one_star_pct
FROM CustomerType ct
JOIN dim_customers c ON ct.customer_unique_id = c.customer_unique_id
JOIN fact_orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY ct.buyer_segment;