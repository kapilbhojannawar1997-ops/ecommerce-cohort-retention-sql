-- E-Commerce Funnel & Cohort Retention Analysis Queries

-- 1. Monthly Acquisition Cohort Retention Matrix
WITH user_first_purchase AS (
    SELECT 
        user_id,
        DATE_TRUNC('month', MIN(order_timestamp)) AS cohort_month
    FROM orders
    WHERE order_status = 'COMPLETED'
    GROUP BY user_id
),
user_activity AS (
    SELECT 
        o.user_id,
        ufp.cohort_month,
        DATE_TRUNC('month', o.order_timestamp) AS activity_month,
        (EXTRACT(YEAR FROM DATE_TRUNC('month', o.order_timestamp)) - EXTRACT(YEAR FROM ufp.cohort_month)) * 12 +
        (EXTRACT(MONTH FROM DATE_TRUNC('month', o.order_timestamp)) - EXTRACT(MONTH FROM ufp.cohort_month)) AS period_number
    FROM orders o
    JOIN user_first_purchase ufp ON o.user_id = ufp.user_id
    WHERE o.order_status = 'COMPLETED'
),
cohort_size AS (
    SELECT 
        cohort_month,
        COUNT(DISTINCT user_id) AS total_cohort_users
    FROM user_first_purchase
    GROUP BY cohort_month
)
SELECT 
    ua.cohort_month,
    cs.total_cohort_users,
    ua.period_number,
    COUNT(DISTINCT ua.user_id) AS active_users,
    ROUND((COUNT(DISTINCT ua.user_id)::DECIMAL / cs.total_cohort_users) * 100, 2) AS retention_rate_percent
FROM user_activity ua
JOIN cohort_size cs ON ua.cohort_month = cs.cohort_month
GROUP BY ua.cohort_month, cs.total_cohort_users, ua.period_number
ORDER BY ua.cohort_month, ua.period_number;

-- 2. Repeat Purchase Rate (30, 60, 90 Days)
WITH order_counts AS (
    SELECT 
        user_id,
        COUNT(order_id) AS total_orders,
        MIN(order_timestamp) AS first_order_date,
        MAX(order_timestamp) AS latest_order_date
    FROM orders
    WHERE order_status = 'COMPLETED'
    GROUP BY user_id
)
SELECT 
    COUNT(DISTINCT user_id) AS total_customers,
    COUNT(DISTINCT CASE WHEN total_orders > 1 THEN user_id END) AS repeat_customers,
    ROUND((COUNT(DISTINCT CASE WHEN total_orders > 1 THEN user_id END)::DECIMAL / COUNT(DISTINCT user_id)) * 100, 2) AS repeat_purchase_rate_percent
FROM order_counts;

-- 3. Conversion Funnel Drop-off Metrics
WITH funnel_events AS (
    SELECT 
        session_id,
        MAX(CASE WHEN event_name = 'page_view' THEN 1 ELSE 0 END) AS step_1_page_view,
        MAX(CASE WHEN event_name = 'product_view' THEN 1 ELSE 0 END) AS step_2_product_view,
        MAX(CASE WHEN event_name = 'add_to_cart' THEN 1 ELSE 0 END) AS step_3_add_to_cart,
        MAX(CASE WHEN event_name = 'checkout_initiated' THEN 1 ELSE 0 END) AS step_4_checkout,
        MAX(CASE WHEN event_name = 'order_completed' THEN 1 ELSE 0 END) AS step_5_order_completed
    FROM web_events
    GROUP BY session_id
)
SELECT 
    SUM(step_1_page_view) AS page_views,
    SUM(step_2_product_view) AS product_views,
    ROUND(SUM(step_2_product_view)::DECIMAL / NULLIF(SUM(step_1_page_view), 0) * 100, 2) AS view_to_product_rate,
    SUM(step_3_add_to_cart) AS cart_additions,
    ROUND(SUM(step_3_add_to_cart)::DECIMAL / NULLIF(SUM(step_2_product_view), 0) * 100, 2) AS product_to_cart_rate,
    SUM(step_4_checkout) AS checkouts_started,
    ROUND(SUM(step_4_checkout)::DECIMAL / NULLIF(SUM(step_3_add_to_cart), 0) * 100, 2) AS cart_to_checkout_rate,
    SUM(step_5_order_completed) AS completed_orders,
    ROUND(SUM(step_5_order_completed)::DECIMAL / NULLIF(SUM(step_4_checkout), 0) * 100, 2) AS checkout_to_order_rate,
    ROUND(SUM(step_5_order_completed)::DECIMAL / NULLIF(SUM(step_1_page_view), 0) * 100, 2) AS overall_funnel_conversion_rate
FROM funnel_events;
