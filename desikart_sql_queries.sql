CREATE TABLE customer_orders (
    Customer_ID VARCHAR(20),
    Customer_Name VARCHAR(100),
    Gender VARCHAR(20),
    Age INTEGER,
    City VARCHAR(100),
    State VARCHAR(100),
    Registration_Date DATE,
    Order_ID VARCHAR(20),
    Order_Date DATE,
    Product_ID VARCHAR(20),
    Product_Category VARCHAR(50),
    Product_Name VARCHAR(150),
    Quantity INTEGER,
    Unit_Price_INR NUMERIC(12,2),
    Discount NUMERIC(5,2),
    Payment_Method VARCHAR(50),
    Order_Status VARCHAR(30),
    Total_Amount NUMERIC(12,2),

    Flag_State_Fixed BOOLEAN,
    Flag_Reg_After_Order BOOLEAN,
    Flag_Bad_Qty BOOLEAN,
    Flag_Qty_Outlier BOOLEAN,
    Flag_Bad_Price BOOLEAN,
    Flag_Price_Outlier BOOLEAN,
    Flag_Bad_Discount BOOLEAN,
    Flag_Bad_Age BOOLEAN,

    Expected_Total NUMERIC(12,2),
    Flag_Total_Fixed BOOLEAN,
    Flag_Total_Unreliable BOOLEAN,

    Flag_Customer_Name_Missing BOOLEAN,
    Flag_Gender_Missing BOOLEAN,
    Flag_City_Missing BOOLEAN,
    Flag_Payment_Method_Missing BOOLEAN,

    Age_Filled INTEGER,
    Flag_Age_Estimated BOOLEAN,
    Age_Group VARCHAR(20),

    Flag_No_Order_Date BOOLEAN,
    Flag_Order_Date_Estimated BOOLEAN
);

Select * from customer_orders

CREATE TABLE customer_rfm (
    Customer_ID VARCHAR(20) PRIMARY KEY,
    Frequency INTEGER,
    Monetary NUMERIC(12,2),
    Recency INTEGER,
    R INTEGER,
    M INTEGER,
    F INTEGER,
    RFM_Score INTEGER,
    Segment VARCHAR(50)
);

Select * from customer_rfm

-- 12067
SELECT COUNT(*) FROM customer_orders; 

-- 2000
SELECT COUNT(DISTINCT customer_id) FROM customer_orders;    

-- 8273
SELECT COUNT(DISTINCT order_id) FROM customer_orders; 

-- 1915
SELECT COUNT(*) FROM customer_rfm;  

-- 2024-01-01, 2025-12-31
SELECT MIN(order_date), MAX(order_date) FROM customer_orders; 

-- 0
SELECT COUNT(*) - COUNT(order_date) AS null_dates FROM customer_orders;   


-- 15493274.40
SELECT ROUND(SUM(total_amount), 2)
FROM customer_orders
WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL;   



-- Q1. Order lines per order status
SELECT order_status, COUNT(*) AS lines
FROM customer_orders
GROUP BY order_status
ORDER BY lines DESC;




-- Q2. Top 5 cities by distinct customers
SELECT city, COUNT(DISTINCT customer_id) AS customers
FROM customer_orders
WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL AND city IS NOT NULL
GROUP BY city
ORDER BY customers DESC
LIMIT 5;


-- Q3. Revenue per product category
SELECT product_category, ROUND(SUM(total_amount), 2) AS revenue
FROM customer_orders
WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
GROUP BY product_category
ORDER BY revenue DESC;


-- Q4. Top 5 customers by revenue (with orders)
SELECT customer_id, COUNT(DISTINCT order_id) AS orders, ROUND(SUM(total_amount), 2) AS revenue
FROM customer_orders
WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
GROUP BY customer_id
ORDER BY revenue DESC
LIMIT 5;

-- Q5. Orders per payment method
SELECT COALESCE(payment_method, 'Not recorded') AS payment_method,
       COUNT(DISTINCT order_id) AS orders
FROM customer_orders
WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
GROUP BY COALESCE(payment_method, 'Not recorded')
ORDER BY orders DESC;

-- Q6. Revenue by buyer type
SELECT CASE WHEN frequency = 1 THEN '1 One-time'
            WHEN frequency BETWEEN 2 AND 4 THEN '2 Occasional (2-4)'
            ELSE '3 Frequent (5+)' END AS buyer_type,
       COUNT(*) AS customers,
       ROUND(SUM(monetary), 2) AS revenue,
       ROUND(100.0 * SUM(monetary) / (SELECT SUM(monetary) FROM customer_rfm), 1) AS pct_revenue
FROM customer_rfm
GROUP BY 1
ORDER BY 1;


-- Q7. What do Champions buy?
SELECT t.product_category, ROUND(SUM(t.total_amount), 2) AS revenue
FROM customer_orders t
JOIN customer_rfm r ON t.customer_id = r.customer_id
WHERE t.order_status IN ('Delivered', 'Shipped') AND t.order_date IS NOT NULL
  AND r.segment = 'Champions'
GROUP BY t.product_category
ORDER BY revenue DESC


-- Q8. Average discount per segment
SELECT r.segment, ROUND(AVG(t.discount), 1) AS avg_discount
FROM customer_orders t
JOIN customer_rfm r ON t.customer_id = r.customer_id
WHERE t.order_status IN ('Delivered', 'Shipped') AND t.order_date IS NOT NULL
GROUP BY r.segment
ORDER BY avg_discount DESC;

-- Q9. Customers with more than 10 valid orders
SELECT COUNT(*) AS customers
FROM (
    SELECT customer_id
    FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
    GROUP BY customer_id
    HAVING COUNT(DISTINCT order_id) > 10
) heavy;


-- Q10. Customers who spent above the average
SELECT COUNT(*) AS customers_above_avg,
       ROUND((SELECT AVG(monetary) FROM customer_rfm), 2) AS avg_spend
FROM customer_rfm
WHERE monetary > (SELECT AVG(monetary) FROM customer_rfm);


-- Q11. Customers who never completed an order
SELECT COUNT(*) AS never_completed
FROM (SELECT DISTINCT customer_id FROM customer_orders) c
LEFT JOIN customer_rfm r ON c.customer_id = r.customer_id
WHERE r.customer_id IS NULL;



-- Q12. Top 10 customers with orders, last order and segment
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
),
cust AS (
    SELECT customer_id,customer_name, COUNT(DISTINCT order_id) AS orders,
           SUM(total_amount) AS revenue, MAX(order_date) AS last_order
    FROM valid
    GROUP BY customer_id,customer_name
)
SELECT c.customer_id,c.customer_name, c.orders, ROUND(c.revenue, 2) AS revenue, c.last_order, r.segment
FROM cust c
JOIN customer_rfm r ON c.customer_id = r.customer_id
ORDER BY c.revenue DESC
LIMIT 10;


-- Q13. Monthly revenue and orders
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
)
SELECT TO_CHAR(order_date, 'YYYY-MM') AS month,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(total_amount), 2) AS revenue
FROM valid
GROUP BY 1
ORDER BY 1;

-- Q14. Revenue and share by state
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
)
SELECT state,
       ROUND(SUM(total_amount), 2) AS revenue,
       ROUND(100.0 * SUM(total_amount) / SUM(SUM(total_amount)) OVER (), 1) AS pct_of_revenue
FROM valid
WHERE state IS NOT NULL
GROUP BY state
ORDER BY revenue DESC;


-- Q15. Month-over-month revenue growth
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
),
m AS (
    SELECT TO_CHAR(order_date, 'YYYY-MM') AS month, SUM(total_amount) AS revenue
    FROM valid
    GROUP BY 1
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM m
ORDER BY month;


-- Q16. Top 3 customers inside each segment
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
),
c AS (
    SELECT customer_id, SUM(total_amount) AS revenue
    FROM valid
    GROUP BY customer_id
),
ranked AS (
    SELECT r.segment, c.customer_id, c.revenue,
           ROW_NUMBER() OVER (PARTITION BY r.segment ORDER BY c.revenue DESC) AS rn
    FROM c
    JOIN customer_rfm r ON c.customer_id = r.customer_id
)
SELECT segment, rn AS rank, customer_id, ROUND(revenue, 2) AS revenue
FROM ranked
WHERE rn <= 3
ORDER BY segment, rn;


-- Q17. Running total of revenue by month
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
),
m AS (
    SELECT TO_CHAR(order_date, 'YYYY-MM') AS month, SUM(total_amount) AS revenue
    FROM valid
    GROUP BY 1
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS running_total
FROM m
ORDER BY month;


-- Q18. Days between first and second order
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
),
orders AS (
    SELECT customer_id, order_id, MIN(order_date) AS order_date
    FROM valid
    GROUP BY customer_id, order_id
),
numbered AS (
    SELECT customer_id, order_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS rn
    FROM orders
)
SELECT COUNT(*) AS customers_with_2_orders,
       ROUND(AVG(b.order_date - a.order_date), 1) AS avg_days_to_second_order
FROM numbered a
JOIN numbered b ON a.customer_id = b.customer_id AND a.rn = 1 AND b.rn = 2;



-- Q19. Best category in each city and its share of that city
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
),
cc AS (
    SELECT city, product_category, SUM(total_amount) AS rev
    FROM valid
    WHERE city IS NOT NULL
    GROUP BY city, product_category
),
ranked AS (
    SELECT city, product_category, rev,
           RANK() OVER (PARTITION BY city ORDER BY rev DESC) AS rk,
           100.0 * rev / SUM(rev) OVER (PARTITION BY city) AS pct_of_city
    FROM cc
)
SELECT city, product_category, ROUND(rev, 2) AS revenue, ROUND(pct_of_city, 1) AS pct_of_city
FROM ranked
WHERE rk = 1
ORDER BY revenue DESC
LIMIT 8;


-- Q20. Bought in 2024 but not in 2025 (churn list size)
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
),
y AS (
    SELECT customer_id, EXTRACT(YEAR FROM order_date) AS yr, SUM(total_amount) AS rev
    FROM valid
    GROUP BY 1, 2
)
SELECT COUNT(*) AS customers, ROUND(SUM(rev), 2) AS revenue_2024
FROM y
WHERE yr = 2024
  AND customer_id NOT IN (SELECT customer_id FROM y WHERE yr = 2025);





-- Q21. 10 highest-value At Risk customers to contact first
SELECT customer_id, frequency AS orders, ROUND(monetary, 2) AS total_spent, recency AS days_since_last_order
FROM customer_rfm
WHERE segment = 'At Risk'
ORDER BY monetary DESC
LIMIT 10;


-- Q22. Cancellation and return rate by category
SELECT product_category,
       COUNT(*) AS lines,
       ROUND(100.0 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 1) AS cancel_pct,
       ROUND(100.0 * SUM(CASE WHEN order_status = 'Returned'  THEN 1 ELSE 0 END) / COUNT(*), 1) AS return_pct
FROM customer_orders
GROUP BY product_category
ORDER BY return_pct DESC;



-- Q23. Repeat purchase rate by registration quarter
WITH cust AS (
    SELECT customer_id, MIN(registration_date) AS reg_date
    FROM customer_orders
    GROUP BY customer_id
)
SELECT TO_CHAR(c.reg_date, 'YYYY') || '-Q' || TO_CHAR(c.reg_date, 'Q') AS reg_quarter,
       COUNT(*) AS customers,
       SUM(CASE WHEN r.frequency > 1 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0 * SUM(CASE WHEN r.frequency > 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS repeat_pct
FROM cust c
JOIN customer_rfm r ON c.customer_id = r.customer_id
GROUP BY 1
ORDER BY 1;



-- Q24. Share of yearly revenue in Oct-Nov
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
)
SELECT EXTRACT(YEAR FROM order_date) AS year,
       ROUND(100.0 * SUM(CASE WHEN EXTRACT(MONTH FROM order_date) IN (10, 11) THEN total_amount ELSE 0 END)
             / SUM(total_amount), 1) AS oct_nov_share_pct
FROM valid
GROUP BY 1
ORDER BY 1;



-- Q25. Average order value by discount band
WITH valid AS (
    SELECT * FROM customer_orders
    WHERE order_status IN ('Delivered', 'Shipped') AND order_date IS NOT NULL
),
o AS (
    SELECT order_id, MAX(discount) AS discount, SUM(total_amount) AS order_value
    FROM valid
    GROUP BY order_id
)
SELECT CASE WHEN discount = 0 THEN '0%'
            WHEN discount <= 10 THEN '5-10%'
            WHEN discount <= 20 THEN '15-20%'
            ELSE '30%' END AS discount_band,
       COUNT(*) AS orders,
       ROUND(AVG(order_value), 2) AS avg_order_value
FROM o
GROUP BY 1
ORDER BY MIN(discount);