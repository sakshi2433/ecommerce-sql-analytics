--BASIC E-COMMERCE METRICS

--1.TOTAL REVENUE
SELECT 
    SUM(revenue) AS total_revenue
FROM ecommerce_orders;
--2.TOTAL ORDERS
SELECT 
    COUNT(DISTINCT order_id) AS total_orders
FROM ecommerce_orders;
--3.TOTAL CUSTOMERS
SELECT 
    COUNT(DISTINCT customer_id) AS total_customers
FROM ecommerce_orders;
--4.AVG ORDER VALUE
SELECT 
    SUM(revenue) / COUNT(DISTINCT order_id) AS average_order_value
FROM ecommerce_orders;
--5.TOTAL QUANTITY SOLD
SELECT 
    SUM(quantity) AS total_items_sold
FROM ecommerce_orders;
--6.AVG ITEMS PER ORDER
SELECT 
    SUM(quantity) / COUNT(DISTINCT order_id) AS avg_items_per_order
FROM ecommerce_orders;
--7.REVENUE BY CHANNEL
SELECT 
    channel,
    SUM(revenue) AS revenue
FROM ecommerce_orders
GROUP BY channel
ORDER BY revenue DESC;
--8.REVENUE BY DEVICE
SELECT 
    device,
    SUM(revenue) AS revenue
FROM ecommerce_orders
GROUP BY device
ORDER BY revenue DESC;

--PRODUCT & CATEGORY ANALYTICS

--1.REVENUE BY CATEGORY
SELECT 
    category,
    SUM(revenue) AS total_revenue
FROM ecommerce_orders
GROUP BY category
ORDER BY total_revenue DESC;
--2.TOTAL ORDERS BY CATEGORY
SELECT 
    category,
    COUNT(DISTINCT order_id) AS order_count
FROM ecommerce_orders
GROUP BY category
ORDER BY order_count DESC;
--3.BEST SELLING PRODUCTS
SELECT 
    product_id,
    SUM(quantity) AS total_quantity_sold
FROM ecommerce_orders
GROUP BY product_id
ORDER BY total_quantity_sold DESC
LIMIT 10;
--4.TOP REVENUE GENERATING PRODUCTS
SELECT 
    product_id,
    SUM(revenue) AS product_revenue
FROM ecommerce_orders
GROUP BY product_id
ORDER BY product_revenue DESC
LIMIT 10;
--5.CATEGORY WISE MONTHLY REVENUE TREND
SELECT 
    DATE_TRUNC('month', order_date) AS month,
    category,
    SUM(revenue) AS monthly_revenue
FROM ecommerce_orders
GROUP BY month, category
ORDER BY month, category;
--6.AVG ORDER VALUE BY CATEGORY
SELECT 
    category,
    SUM(revenue) / COUNT(DISTINCT order_id) AS category_aov
FROM ecommerce_orders
GROUP BY category
ORDER BY category_aov DESC;
--7.RETURN RATE BY CATEGORY
SELECT
    category,
    COUNT(*) FILTER (WHERE order_status = 'returned') * 100.0 / COUNT(*) AS return_rate_percent
FROM ecommerce_orders
GROUP BY category
ORDER BY return_rate_percent DESC;

--CUSTOMER ANALYTICS

--1.TOP 10 CUSTOMERS BY REVENUE
SELECT 
    customer_id,
    SUM(revenue) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM ecommerce_orders
GROUP BY customer_id
ORDER BY total_revenue DESC
LIMIT 10;
--2.TOP 10 CUSTOMERS BY NUMBER OF ORDERS
SELECT 
    customer_id,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(revenue) AS total_revenue
FROM ecommerce_orders
GROUP BY customer_id
ORDER BY total_orders DESC
LIMIT 10;
--3.REPEAT CUSTOMER RATE
WITH customer_orders AS (
    SELECT 
        customer_id,
        COUNT(DISTINCT order_id) AS orders_count
    FROM ecommerce_orders
    GROUP BY customer_id
),
agg AS (
    SELECT
        COUNT(*) AS total_customers,
        COUNT(*) FILTER (WHERE orders_count > 1) AS repeat_customers
    FROM customer_orders
)
SELECT
    total_customers,
    repeat_customers,
    repeat_customers * 100.0 / total_customers AS repeat_customer_rate_percent
FROM agg;
--4.CUSTOMER LIFETIME VALUE
SELECT 
    customer_id,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(revenue) AS lifetime_revenue,
    AVG(revenue) AS avg_revenue_per_order
FROM ecommerce_orders
GROUP BY customer_id
ORDER BY lifetime_revenue DESC;
--5.NEW VS RETURNING CUSTOMERS BY MONTH
WITH first_purchase AS (
    SELECT
        customer_id,
        MIN(order_date) AS first_order_date
    FROM ecommerce_orders
    GROUP BY customer_id
),
orders_with_flags AS (
    SELECT
        e.customer_id,
        e.order_id,
        e.order_date,
        DATE_TRUNC('month', e.order_date) AS order_month,
        CASE 
            WHEN DATE_TRUNC('month', e.order_date) = DATE_TRUNC('month', f.first_order_date)
                THEN 'New'
            ELSE 'Returning'
        END AS customer_type
    FROM ecommerce_orders e
    JOIN first_purchase f
        ON e.customer_id = f.customer_id
)
SELECT
    order_month,
    customer_type,
    COUNT(DISTINCT customer_id) AS customers_count
FROM orders_with_flags
GROUP BY order_month, customer_type
ORDER BY order_month, customer_type;
--6.CUSTOMER SEGMENTATION BY LIFETIME REVENUE
WITH clv AS (
    SELECT 
        customer_id,
        SUM(revenue) AS lifetime_revenue
    FROM ecommerce_orders
    GROUP BY customer_id
),
segmented AS (
    SELECT
        customer_id,
        lifetime_revenue,
        NTILE(3) OVER (ORDER BY lifetime_revenue) AS revenue_tercile
    FROM clv
)
SELECT
    CASE 
        WHEN revenue_tercile = 1 THEN 'Low value'
        WHEN revenue_tercile = 2 THEN 'Medium value'
        WHEN revenue_tercile = 3 THEN 'High value'
    END AS customer_segment,
    COUNT(*) AS customers_count,
    AVG(lifetime_revenue) AS avg_lifetime_revenue
FROM segmented
GROUP BY customer_segment
ORDER BY avg_lifetime_revenue;
--7.ACTIVE CUSTOMERS BY MONTH
SELECT
    DATE_TRUNC('month', order_date) AS month,
    COUNT(DISTINCT customer_id) AS active_customers
FROM ecommerce_orders
GROUP BY month
ORDER BY month;

--COHORTS & MONTH-OVER-MONTH GROWTH

--1.MONTH-OVER-MONTH REVENUE GROWTH
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', order_date) AS month,
        SUM(revenue) AS revenue
    FROM ecommerce_orders
    GROUP BY month
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month)) 
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0) * 100, 
    2) AS mom_growth_percent
FROM monthly_revenue
ORDER BY month;
--2.MONTHLY ACTIVE CUSTOMERS
SELECT
    DATE_TRUNC('month', order_date) AS month,
    COUNT(DISTINCT customer_id) AS active_customers
FROM ecommerce_orders
GROUP BY month
ORDER BY month;
--3.CUSTOMER COHORT ASSIGNMENT
WITH first_purchase AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date)) AS cohort_month
    FROM ecommerce_orders
    GROUP BY customer_id
)
SELECT * FROM first_purchase
ORDER BY cohort_month;
--4.COHORT MONTHLY ACTIVITY TABLE
WITH first_purchase AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date)) AS cohort_month
    FROM ecommerce_orders
    GROUP BY customer_id
),
orders AS (
    SELECT
        o.customer_id,
        DATE_TRUNC('month', o.order_date) AS order_month
    FROM ecommerce_orders o
)
SELECT
    f.cohort_month,
    o.order_month,
    COUNT(DISTINCT o.customer_id) AS active_customers
FROM first_purchase f
JOIN orders o
    ON f.customer_id = o.customer_id
GROUP BY f.cohort_month, o.order_month
ORDER BY f.cohort_month, o.order_month;
--5.COHORT RETENTION MATRIX
WITH first_purchase AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date)) AS cohort_month
    FROM ecommerce_orders
    GROUP BY customer_id
),
monthly_orders AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', order_date) AS order_month
    FROM ecommerce_orders
),
cohort_activity AS (
    SELECT
        fp.cohort_month,
        mo.order_month,
        COUNT(DISTINCT mo.customer_id) AS customers_active
    FROM first_purchase fp
    JOIN monthly_orders mo USING (customer_id)
    GROUP BY fp.cohort_month, mo.order_month
),
cohort_matrix AS (
    SELECT
        cohort_month,
        order_month,
        customers_active,
        EXTRACT(MONTH FROM order_month) - EXTRACT(MONTH FROM cohort_month)
        + 12 * (EXTRACT(YEAR FROM order_month) - EXTRACT(YEAR FROM cohort_month)) AS period_number
    FROM cohort_activity
)
SELECT
    cohort_month,
    period_number,
    customers_active
FROM cohort_matrix
ORDER BY cohort_month, period_number;

--RFM SEGMENTATION

--1.COMPUTE RECENCY,FREQUENCY,MONETARY FOR EACH CUSTOMER
WITH rfm AS (
    SELECT
        customer_id,
        MAX(order_date) AS last_order_date,
        COUNT(DISTINCT order_id) AS frequency,
        SUM(revenue) AS monetary
    FROM ecommerce_orders
    GROUP BY customer_id
),
reference_date AS (
    SELECT MAX(order_date) AS max_date FROM ecommerce_orders
)
SELECT
    r.customer_id,
    (SELECT max_date FROM reference_date) - r.last_order_date AS recency,
    r.frequency,
    r.monetary
FROM rfm r
ORDER BY monetary DESC;
--2.ADD RFM SCORES USING NTILE(5)
WITH rfm_raw AS (
    SELECT
        customer_id,
        MAX(order_date) AS last_order_date,
        COUNT(DISTINCT order_id) AS frequency,
        SUM(revenue) AS monetary
    FROM ecommerce_orders
    GROUP BY customer_id
),
reference_date AS (
    SELECT MAX(order_date) AS max_date FROM ecommerce_orders
),
rfm AS (
    SELECT
        r.customer_id,
        (SELECT max_date FROM reference_date) - r.last_order_date AS recency,
        r.frequency,
        r.monetary
    FROM rfm_raw r
),
rfm_scores AS (
    SELECT
        customer_id,
        recency,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY recency DESC) AS recency_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS frequency_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS monetary_score
    FROM rfm
)
SELECT *
FROM rfm_scores
ORDER BY recency_score DESC, frequency_score DESC, monetary_score DESC;
--3.RFM SEGMENTATION LABELS
WITH rfm_raw AS (
    SELECT
        customer_id,
        MAX(order_date) AS last_order_date,
        COUNT(DISTINCT order_id) AS frequency,
        SUM(revenue) AS monetary
    FROM ecommerce_orders
    GROUP BY customer_id
),
reference_date AS (
    SELECT MAX(order_date) AS max_date FROM ecommerce_orders
),
rfm AS (
    SELECT
        r.customer_id,
        (SELECT max_date FROM reference_date) - r.last_order_date AS recency,
        r.frequency,
        r.monetary
    FROM rfm_raw r
),
rfm_scores AS (
    SELECT
        customer_id,
        recency,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY recency DESC) AS recency_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS frequency_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS monetary_score
    FROM rfm
)
SELECT
    customer_id,
    recency,
    frequency,
    monetary,
    recency_score,
    frequency_score,
    monetary_score,
    CASE
        WHEN recency_score >= 4 AND frequency_score >= 4 AND monetary_score >= 4 THEN 'Gold'
        WHEN recency_score >= 3 AND frequency_score >= 3 AND monetary_score >= 3 THEN 'Silver'
        ELSE 'Bronze'
    END AS rfm_segment
FROM rfm_scores
ORDER BY rfm_segment DESC, monetary DESC;
