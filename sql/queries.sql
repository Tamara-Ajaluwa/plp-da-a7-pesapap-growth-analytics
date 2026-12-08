-- ============================================================================

-- PesaPap Fintech Growth Analytics - SQL Queries (Validation + Questions a–h)

-- ============================================================================

-- Validation Query: Quantify transactions occurring before user signup_date (data integrity check)
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS pre_signup_anomalies,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS anomaly_pct,
    SUM(CASE WHEN t.txn_date >= u.signup_date THEN 1 ELSE 0 END) AS valid_transactions
FROM transactions t
JOIN users u ON t.user_id = u.user_id;

SELECT COUNT(DISTINCT user_id) AS total_users
FROM users;

-- Question B: What are PesaPap's total revenue, transaction count, active users, and average transaction value (ATV) for valid post-signup activity?
SELECT
    ROUND(SUM(t.amount), 2) AS total_revenue_kes,
    COUNT(t.txn_id) AS total_transactions,
    COUNT(DISTINCT t.user_id) AS active_users,
    ROUND(AVG(t.amount), 2) AS avg_transaction_value_kes,
    ROUND(1.0 * COUNT(t.txn_id) / COUNT(DISTINCT t.user_id), 2) AS txns_per_active_user
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date;

-- Question C: What is PesaPap's monthly revenue, transaction volume, active users, and month-over-month (MoM) revenue growth?
WITH monthly_metrics AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS txn_month,
        COUNT(t.txn_id) AS monthly_txns,
        COUNT(DISTINCT t.user_id) AS monthly_active_users,
        ROUND(SUM(t.amount), 2) AS monthly_revenue_kes
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY strftime('%Y-%m', t.txn_date)
)
SELECT
    txn_month,
    monthly_txns,
    monthly_active_users,
    monthly_revenue_kes,
    LAG(monthly_revenue_kes) OVER (ORDER BY txn_month) AS prev_month_revenue_kes,
    ROUND(
        100.0 * (monthly_revenue_kes - LAG(monthly_revenue_kes) OVER (ORDER BY txn_month))
        / NULLIF(LAG(monthly_revenue_kes) OVER (ORDER BY txn_month), 0),
        2
    ) AS mom_revenue_growth_pct
FROM monthly_metrics
ORDER BY txn_month;

-- Question D: What is the share of signed-up users, valid transactions, revenue, and average transaction value (ATV) across each acquisition channel?
WITH channel_summary AS (
    SELECT
        u.acquisition_channel,
        COUNT(DISTINCT u.user_id) AS total_users,
        COUNT(DISTINCT CASE WHEN t.txn_date >= u.signup_date THEN t.user_id END) AS active_users,
        COUNT(CASE WHEN t.txn_date >= u.signup_date THEN t.txn_id END) AS total_txns,
        ROUND(COALESCE(SUM(CASE WHEN t.txn_date >= u.signup_date THEN t.amount END), 0), 2) AS total_revenue_kes
    FROM users u
    LEFT JOIN transactions t ON u.user_id = t.user_id
    GROUP BY u.acquisition_channel
)
SELECT
    acquisition_channel,
    total_users,
    active_users,
    ROUND(100.0 * active_users / NULLIF(total_users, 0), 2) AS activation_rate_pct,
    total_txns,
    ROUND(100.0 * total_txns / NULLIF(SUM(total_txns) OVER (), 0), 2) AS txn_share_pct,
    total_revenue_kes,
    ROUND(100.0 * total_revenue_kes / NULLIF(SUM(total_revenue_kes) OVER (), 0), 2) AS revenue_share_pct,
    ROUND(total_revenue_kes / NULLIF(total_txns, 0), 2) AS avg_transaction_value_kes
FROM channel_summary
ORDER BY total_revenue_kes DESC;

-- Question E: How do transaction volume, active users, total revenue, revenue share, and average transaction value (ATV) compare across PesaPap products?
WITH product_metrics AS (
    SELECT
        t.product,
        COUNT(t.txn_id) AS total_txns,
        COUNT(DISTINCT t.user_id) AS active_users,
        ROUND(SUM(t.amount), 2) AS total_revenue_kes,
        ROUND(AVG(t.amount), 2) AS avg_transaction_value_kes
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY t.product
)
SELECT
    product,
    total_txns,
    ROUND(100.0 * total_txns / NULLIF(SUM(total_txns) OVER (), 0), 2) AS txn_share_pct,
    active_users,
    total_revenue_kes,
    ROUND(100.0 * total_revenue_kes / NULLIF(SUM(total_revenue_kes) OVER (), 0), 2) AS revenue_share_pct,
    avg_transaction_value_kes
FROM product_metrics
ORDER BY total_revenue_kes DESC;

-- Question F: How do signed-up users, activation rate, valid transactions, revenue share, and average transaction value (ATV) compare across counties?
WITH county_metrics AS (
    SELECT
        u.county,
        COUNT(DISTINCT u.user_id) AS total_users,
        COUNT(DISTINCT CASE WHEN t.txn_date >= u.signup_date THEN t.user_id END) AS active_users,
        COUNT(CASE WHEN t.txn_date >= u.signup_date THEN t.txn_id END) AS total_txns,
        ROUND(COALESCE(SUM(CASE WHEN t.txn_date >= u.signup_date THEN t.amount END), 0), 2) AS total_revenue_kes
    FROM users u
    LEFT JOIN transactions t ON u.user_id = t.user_id
    GROUP BY u.county
)
SELECT
    county,
    total_users,
    active_users,
    ROUND(100.0 * active_users / NULLIF(total_users, 0), 2) AS activation_rate_pct,
    total_txns,
    ROUND(100.0 * total_txns / NULLIF(SUM(total_txns) OVER (), 0), 2) AS txn_share_pct,
    total_revenue_kes,
    ROUND(100.0 * total_revenue_kes / NULLIF(SUM(total_revenue_kes) OVER (), 0), 2) AS revenue_share_pct,
    ROUND(total_revenue_kes / NULLIF(total_txns, 0), 2) AS avg_transaction_value_kes
FROM county_metrics
ORDER BY total_revenue_kes DESC;

-- Question G: How do monthly transaction volume and revenue break down across transaction value tiers (High, Medium, Low), and what is each tier's month-over-month revenue growth?
WITH tiered_monthly_txns AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS txn_month,
        CASE
            WHEN t.amount >= 2000 THEN 'High Value (>= 2,000 KES)'
            WHEN t.amount >= 500 THEN 'Medium Value (500 - 1,999 KES)'
            ELSE 'Low Value (< 500 KES)'
        END AS txn_tier,
        COUNT(t.txn_id) AS txn_count,
        ROUND(SUM(t.amount), 2) AS tier_revenue_kes
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY
        strftime('%Y-%m', t.txn_date),
        CASE
            WHEN t.amount >= 2000 THEN 'High Value (>= 2,000 KES)'
            WHEN t.amount >= 500 THEN 'Medium Value (500 - 1,999 KES)'
            ELSE 'Low Value (< 500 KES)'
        END
)
SELECT
    txn_month,
    txn_tier,
    txn_count,
    tier_revenue_kes,
    LAG(tier_revenue_kes) OVER (PARTITION BY txn_tier ORDER BY txn_month) AS prev_month_tier_revenue_kes,
    ROUND(
        100.0 * (tier_revenue_kes - LAG(tier_revenue_kes) OVER (PARTITION BY txn_tier ORDER BY txn_month))
        / NULLIF(LAG(tier_revenue_kes) OVER (PARTITION BY txn_tier ORDER BY txn_month), 0),
        2
    ) AS mom_tier_growth_pct
FROM tiered_monthly_txns
ORDER BY txn_tier, txn_month;

-- Question H: How do monthly active users, transaction volume, total revenue, and month-over-month (MoM) revenue growth compare between Control (Group A) and Treatment (Group B)?
WITH group_monthly_activity AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS txn_month,
        CASE
            WHEN e."group" = 'B' THEN 'Group B - Treatment (Simplified Signup)'
            ELSE 'Group A - Control (Standard Signup)'
        END AS experiment_arm,
        COUNT(DISTINCT t.user_id) AS active_users,
        COUNT(t.txn_id) AS total_txns,
        ROUND(SUM(t.amount), 2) AS total_revenue_kes,
        ROUND(SUM(t.amount) / NULLIF(COUNT(DISTINCT t.user_id), 0), 2) AS arpu_kes
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    JOIN experiment e ON u.user_id = e.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY
        strftime('%Y-%m', t.txn_date),
        CASE
            WHEN e."group" = 'B' THEN 'Group B - Treatment (Simplified Signup)'
            ELSE 'Group A - Control (Standard Signup)'
        END
)
SELECT
    txn_month,
    experiment_arm,
    active_users,
    total_txns,
    total_revenue_kes,
    arpu_kes,
    LAG(total_revenue_kes) OVER (PARTITION BY experiment_arm ORDER BY txn_month) AS prev_month_revenue_kes,
    ROUND(
        100.0 * (total_revenue_kes - LAG(total_revenue_kes) OVER (PARTITION BY experiment_arm ORDER BY txn_month))
        / NULLIF(LAG(total_revenue_kes) OVER (PARTITION BY experiment_arm ORDER BY txn_month), 0),
        2
    ) AS mom_revenue_growth_pct
FROM group_monthly_activity
ORDER BY experiment_arm, txn_month;
