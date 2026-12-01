-- VALIDATION: How many transactions are dated before the user's signup date?
SELECT
    COUNT(*) AS txns_before_signup,
    (SELECT COUNT(*) FROM transactions) AS total_txns,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM transactions), 1) AS pct_of_txns,
    ROUND(SUM(t.amount), 0) AS value_before_signup
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date < u.signup_date;

-- VALIDATION (users): How many users have at least one transaction before their signup date?
SELECT COUNT(DISTINCT t.user_id) AS users_affected
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date < u.signup_date;

-- CLEAN VIEW: Which transactions are valid (on or after signup) and used in all analysis?
DROP VIEW IF EXISTS transactions_clean;
CREATE VIEW transactions_clean AS
SELECT t.*
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date;

-- (a) What is the total transaction value and transaction count for each product?
SELECT
    product,
    COUNT(*)              AS txn_count,
    ROUND(SUM(amount), 0) AS total_value
FROM transactions_clean
GROUP BY product
ORDER BY total_value DESC;

-- (b) Which five counties generate the most transaction value?
SELECT
    u.county,
    COUNT(*)                AS txn_count,
    ROUND(SUM(t.amount), 0) AS total_value
FROM transactions_clean AS t
JOIN users AS u ON t.user_id = u.user_id
GROUP BY u.county
ORDER BY total_value DESC
LIMIT 5;

-- (c) What is the monthly transaction value, and how does it accumulate over time?
WITH monthly AS (
    SELECT
        strftime('%Y-%m', txn_date) AS month,
        ROUND(SUM(amount), 0)       AS monthly_value
    FROM transactions_clean
    GROUP BY strftime('%Y-%m', txn_date)
)
SELECT
    month,
    monthly_value,
    SUM(monthly_value) OVER (ORDER BY month) AS running_total
FROM monthly
ORDER BY month;

-- (d) Which acquisition channels bring the most transaction value?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT t.user_id) AS active_users,
    COUNT(*)                  AS txn_count,
    ROUND(SUM(t.amount), 0)   AS total_value,
    ROUND(AVG(t.amount), 0)   AS avg_txn_value
FROM transactions_clean AS t
JOIN users AS u ON t.user_id = u.user_id
GROUP BY u.acquisition_channel
ORDER BY total_value DESC;

-- (e) Who are the ten highest-value users, ranked by total transaction value?
WITH user_value AS (
    SELECT
        user_id,
        COUNT(*)              AS txn_count,
        ROUND(SUM(amount), 0) AS total_value
    FROM transactions_clean
    GROUP BY user_id
),
ranked AS (
    SELECT
        user_id,
        txn_count,
        total_value,
        RANK() OVER (ORDER BY total_value DESC) AS value_rank
    FROM user_value
)
SELECT *
FROM ranked
WHERE value_rank <= 10
ORDER BY value_rank;

-- (f) Which products have an average transaction value above KES 1,300?
SELECT
    product,
    COUNT(*)              AS txn_count,
    ROUND(AVG(amount), 0) AS avg_txn_value
FROM transactions_clean
GROUP BY product
HAVING AVG(amount) > 1300
ORDER BY avg_txn_value DESC;

-- (g) How many users fall into each value tier (High >= 10,000; Medium >= 4,000; else Low)?
WITH user_value AS (
    SELECT
        user_id,
        SUM(amount) AS total_value
    FROM transactions_clean
    GROUP BY user_id
),
tiered AS (
    SELECT
        user_id,
        total_value,
        CASE
            WHEN total_value >= 10000 THEN 'High'
            WHEN total_value >= 4000  THEN 'Medium'
            ELSE 'Low'
        END AS value_tier
    FROM user_value
)
SELECT
    value_tier,
    COUNT(*)                AS users,
    ROUND(SUM(total_value)) AS tier_value
FROM tiered
GROUP BY value_tier
ORDER BY CASE value_tier WHEN 'High' THEN 1 WHEN 'Medium' THEN 2 ELSE 3 END;

-- (h) How does the number of active users change from one month to the next?
WITH monthly_users AS (
    SELECT
        strftime('%Y-%m', txn_date) AS month,
        COUNT(DISTINCT user_id)     AS active_users
    FROM transactions_clean
    GROUP BY strftime('%Y-%m', txn_date)
),
with_prev AS (
    SELECT
        month,
        active_users,
        LAG(active_users) OVER (ORDER BY month) AS prev_users
    FROM monthly_users
)
SELECT
    month,
    active_users,
    prev_users,
    active_users - prev_users AS change,
    ROUND(100.0 * (active_users - prev_users) / prev_users, 1) AS pct_change,
    CASE
        WHEN prev_users IS NULL           THEN 'n/a (first month)'
        WHEN active_users > prev_users    THEN 'Up'
        WHEN active_users < prev_users    THEN 'Down'
        ELSE 'Flat'
    END AS trend
FROM with_prev
ORDER BY month;
