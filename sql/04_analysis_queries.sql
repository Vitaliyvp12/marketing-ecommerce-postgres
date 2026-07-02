/* ============================================================
   Marketing & E-Commerce Analytics
   Analysis Queries
   ============================================================ */


/* ============================================================
   1. Revenue by month
   Місячна виручка, кількість транзакцій, покупців та AOV
   ============================================================ */

SELECT
    DATE_TRUNC('month', t.timestamp)::date AS revenue_month,
    COUNT(*) AS transactions_count,
    COUNT(DISTINCT t.customer_id) AS paying_customers,
    SUM(t.gross_revenue) AS total_revenue,
    AVG(t.gross_revenue) AS avg_order_value
FROM transactions t
WHERE t.refund_flag = 0
  AND t.gross_revenue IS NOT NULL
GROUP BY DATE_TRUNC('month', t.timestamp)::date
ORDER BY revenue_month;


/* ============================================================
   2. Transactions by product category
   Кількість транзакцій і виручка за категоріями товарів
   ============================================================ */

SELECT
    COALESCE(p.category, 'Unknown') AS product_category,
    COUNT(*) AS transactions_count,
    COUNT(DISTINCT t.customer_id) AS unique_customers,
    SUM(t.quantity) AS total_quantity,
    SUM(t.gross_revenue) AS total_revenue,
    AVG(t.gross_revenue) AS avg_order_value
FROM transactions t
LEFT JOIN products p
    ON p.product_id = t.product_id::INT
WHERE t.refund_flag = 0
  AND t.gross_revenue IS NOT NULL
GROUP BY COALESCE(p.category, 'Unknown')
ORDER BY total_revenue DESC;


/* ============================================================
   3. Top products by revenue
   Топ товарів за виручкою
   ============================================================ */

SELECT
    p.product_id,
    p.category,
    p.brand,
    p.base_price,
    COUNT(*) AS transactions_count,
    SUM(t.quantity) AS total_quantity_sold,
    SUM(t.gross_revenue) AS total_revenue,
    AVG(t.gross_revenue) AS avg_transaction_revenue
FROM transactions t
LEFT JOIN products p
    ON p.product_id = t.product_id::INT
WHERE t.refund_flag = 0
  AND t.gross_revenue IS NOT NULL
  AND t.product_id IS NOT NULL
GROUP BY
    p.product_id,
    p.category,
    p.brand,
    p.base_price
ORDER BY total_revenue DESC
LIMIT 20;


/* ============================================================
   4. Campaign performance
   Ефективність маркетингових кампаній за транзакціями
   campaign_id = 0 трактуємо як No campaign
   ============================================================ */

SELECT
    CASE
        WHEN t.campaign_id = 0 THEN 'No campaign'
        ELSE c.channel
    END AS channel,
    CASE
        WHEN t.campaign_id = 0 THEN 'No campaign'
        ELSE c.objective
    END AS objective,
    CASE
        WHEN t.campaign_id = 0 THEN 'No campaign'
        ELSE c.target_segment
    END AS target_segment,
    t.campaign_id,
    COUNT(*) AS transactions_count,
    COUNT(DISTINCT t.customer_id) AS unique_customers,
    SUM(t.quantity) AS total_quantity,
    SUM(t.gross_revenue) AS total_revenue,
    AVG(t.gross_revenue) AS avg_order_value,
    ROUND(
        100.0 * SUM(CASE WHEN t.refund_flag = 1 THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS refund_rate_pct
FROM transactions t
LEFT JOIN campaigns c
    ON c.campaign_id = t.campaign_id
WHERE t.gross_revenue IS NOT NULL
GROUP BY
    t.campaign_id,
    CASE
        WHEN t.campaign_id = 0 THEN 'No campaign'
        ELSE c.channel
    END,
    CASE
        WHEN t.campaign_id = 0 THEN 'No campaign'
        ELSE c.objective
    END,
    CASE
        WHEN t.campaign_id = 0 THEN 'No campaign'
        ELSE c.target_segment
    END
ORDER BY total_revenue DESC;


/* ============================================================
   5. Conversion funnel by event_type
   Воронка подій за event_type
   Для базової оцінки частку рахуємо від усіх view-подій
   ============================================================ */

WITH event_counts AS (
    SELECT
        event_type,
        COUNT(*) AS events_count,
        COUNT(DISTINCT customer_id) AS unique_customers
    FROM events
    GROUP BY event_type
),
base AS (
    SELECT
        events_count AS view_events
    FROM event_counts
    WHERE event_type = 'view'
)
SELECT
    ec.event_type,
    ec.events_count,
    ec.unique_customers,
    ROUND(
        100.0 * ec.events_count / NULLIF(b.view_events, 0),
        2
    ) AS event_share_vs_view_pct
FROM event_counts ec
CROSS JOIN base b
ORDER BY
    CASE ec.event_type
        WHEN 'view' THEN 1
        WHEN 'add_to_cart' THEN 2
        WHEN 'purchase' THEN 3
        WHEN 'bounce' THEN 4
        ELSE 5
    END;


/* ============================================================
   6. Customer segmentation by country and loyalty_tier
   Сегментація клієнтів за країною та рівнем лояльності
   ============================================================ */

SELECT
    c.country,
    c.loyalty_tier,
    COUNT(DISTINCT c.customer_id) AS customers_count,
    COUNT(t.transaction_id) AS transactions_count,
    COUNT(DISTINCT t.customer_id) AS paying_customers,
    SUM(CASE WHEN t.refund_flag = 0 THEN t.gross_revenue ELSE 0 END) AS total_revenue,
    AVG(CASE WHEN t.refund_flag = 0 THEN t.gross_revenue END) AS avg_order_value,
    ROUND(
        100.0 * COUNT(DISTINCT t.customer_id) / NULLIF(COUNT(DISTINCT c.customer_id), 0),
        2
    ) AS paying_customer_rate_pct
FROM customers c
LEFT JOIN transactions t
    ON t.customer_id = c.customer_id
GROUP BY
    c.country,
    c.loyalty_tier
ORDER BY
    total_revenue DESC NULLS LAST;


/* ============================================================
   7. Refund rate
   Загальний refund rate + refund rate за місяцями
   ============================================================ */

-- Overall refund rate
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN refund_flag = 1 THEN 1 ELSE 0 END) AS refunded_transactions,
    ROUND(
        100.0 * SUM(CASE WHEN refund_flag = 1 THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS refund_rate_pct,
    SUM(CASE WHEN refund_flag = 1 THEN ABS(gross_revenue) ELSE 0 END) AS refunded_revenue_abs
FROM transactions
WHERE gross_revenue IS NOT NULL;


-- Monthly refund rate
SELECT
    DATE_TRUNC('month', timestamp)::date AS transaction_month,
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN refund_flag = 1 THEN 1 ELSE 0 END) AS refunded_transactions,
    ROUND(
        100.0 * SUM(CASE WHEN refund_flag = 1 THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS refund_rate_pct,
    SUM(CASE WHEN refund_flag = 1 THEN ABS(gross_revenue) ELSE 0 END) AS refunded_revenue_abs
FROM transactions
WHERE gross_revenue IS NOT NULL
GROUP BY DATE_TRUNC('month', timestamp)::date
ORDER BY transaction_month;


/* ============================================================
   8. Average order value
   AOV загалом, за місяцями і за категоріями
   ============================================================ */

-- Overall AOV
SELECT
    COUNT(*) AS transactions_count,
    SUM(gross_revenue) AS total_revenue,
    AVG(gross_revenue) AS avg_order_value
FROM transactions
WHERE refund_flag = 0
  AND gross_revenue IS NOT NULL;


-- Monthly AOV
SELECT
    DATE_TRUNC('month', timestamp)::date AS revenue_month,
    COUNT(*) AS transactions_count,
    SUM(gross_revenue) AS total_revenue,
    AVG(gross_revenue) AS avg_order_value
FROM transactions
WHERE refund_flag = 0
  AND gross_revenue IS NOT NULL
GROUP BY DATE_TRUNC('month', timestamp)::date
ORDER BY revenue_month;


-- AOV by product category
SELECT
    COALESCE(p.category, 'Unknown') AS product_category,
    COUNT(*) AS transactions_count,
    SUM(t.gross_revenue) AS total_revenue,
    AVG(t.gross_revenue) AS avg_order_value
FROM transactions t
LEFT JOIN products p
    ON p.product_id = t.product_id::INT
WHERE t.refund_flag = 0
  AND t.gross_revenue IS NOT NULL
GROUP BY COALESCE(p.category, 'Unknown')
ORDER BY avg_order_value DESC;


/* ============================================================
   9. Revenue by acquisition channel
   Виручка за каналом залучення користувача
   ============================================================ */

SELECT
    c.acquisition_channel,
    COUNT(t.transaction_id) AS transactions_count,
    COUNT(DISTINCT t.customer_id) AS paying_customers,
    SUM(t.quantity) AS total_quantity,
    SUM(t.gross_revenue) AS total_revenue,
    AVG(t.gross_revenue) AS avg_order_value
FROM transactions t
LEFT JOIN customers c
    ON c.customer_id = t.customer_id
WHERE t.refund_flag = 0
  AND t.gross_revenue IS NOT NULL
GROUP BY c.acquisition_channel
ORDER BY total_revenue DESC;


/* ============================================================
   10. Experiment group comparison
   Порівняння experiment_group за поведінковими подіями
   ============================================================ */

WITH experiment_events AS (
    SELECT
        experiment_group,
        COUNT(*) AS total_events,
        COUNT(DISTINCT customer_id) AS unique_customers,
        COUNT(DISTINCT session_id) AS sessions_count,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS view_events,
        SUM(CASE WHEN event_type = 'add_to_cart' THEN 1 ELSE 0 END) AS add_to_cart_events,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_events,
        SUM(CASE WHEN event_type = 'bounce' THEN 1 ELSE 0 END) AS bounce_events,
        AVG(session_duration_sec) AS avg_session_duration_sec
    FROM events
    GROUP BY experiment_group
)
SELECT
    experiment_group,
    total_events,
    unique_customers,
    sessions_count,
    view_events,
    add_to_cart_events,
    purchase_events,
    bounce_events,
    avg_session_duration_sec,
    ROUND(100.0 * add_to_cart_events / NULLIF(view_events, 0), 2) AS view_to_cart_rate_pct,
    ROUND(100.0 * purchase_events / NULLIF(add_to_cart_events, 0), 2) AS cart_to_purchase_rate_pct,
    ROUND(100.0 * purchase_events / NULLIF(view_events, 0), 2) AS view_to_purchase_rate_pct,
    ROUND(100.0 * bounce_events / NULLIF(total_events, 0), 2) AS bounce_event_rate_pct
FROM experiment_events
ORDER BY experiment_group;