-- Validation: quantify sign-ups dated before the transaction observation window begins.
SELECT COUNT(*) AS users_before_txn_window,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM users), 2) AS pct_of_users
FROM users
WHERE signup_date < (SELECT MIN(txn_date) FROM transactions);

-- a) Overall transaction, value, and customer activity KPIs.
SELECT COUNT(*) AS transaction_count,
       COUNT(DISTINCT user_id) AS transacting_users,
       ROUND(SUM(amount), 2) AS total_transaction_value_kes,
       ROUND(AVG(amount), 2) AS average_transaction_value_kes,
       MIN(txn_date) AS first_transaction_date,
       MAX(txn_date) AS last_transaction_date
FROM transactions;

-- b) Monthly transaction volume and value.
SELECT strftime('%Y-%m', txn_date) AS transaction_month,
       COUNT(*) AS transaction_count,
       ROUND(SUM(amount), 2) AS transaction_value_kes,
       COUNT(DISTINCT user_id) AS monthly_active_users
FROM transactions
GROUP BY strftime('%Y-%m', txn_date)
ORDER BY transaction_month;

-- c) Acquisition channel performance.
SELECT u.acquisition_channel,
       COUNT(DISTINCT u.user_id) AS signed_up_users,
       COUNT(DISTINCT t.user_id) AS transacting_users,
       ROUND(100.0 * COUNT(DISTINCT t.user_id) / COUNT(DISTINCT u.user_id), 2) AS transacting_user_rate_pct
FROM users u LEFT JOIN transactions t ON u.user_id = t.user_id
GROUP BY u.acquisition_channel
ORDER BY signed_up_users DESC;

-- d) County transaction performance.
SELECT u.county, COUNT(t.txn_id) AS transaction_count,
       COUNT(DISTINCT t.user_id) AS transacting_users,
       ROUND(SUM(t.amount), 2) AS transaction_value_kes
FROM users u LEFT JOIN transactions t ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY transaction_value_kes DESC;

-- e) Payment product mix.
SELECT product, COUNT(*) AS transaction_count,
       ROUND(SUM(amount), 2) AS transaction_value_kes,
       ROUND(AVG(amount), 2) AS average_transaction_value_kes,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM transactions), 2) AS share_of_transactions_pct
FROM transactions
GROUP BY product
ORDER BY transaction_value_kes DESC;

-- f) RFM-style customer activity segments.
WITH customer_rfm AS (
    SELECT user_id,
           CAST(julianday((SELECT MAX(txn_date) FROM transactions)) - julianday(MAX(txn_date)) AS INTEGER) AS recency_days,
           COUNT(*) AS frequency, SUM(amount) AS monetary_value
    FROM transactions GROUP BY user_id
),
scored AS (
    SELECT *,
       CASE WHEN recency_days <= 30 AND frequency >= 5 THEN 'Active & frequent'
            WHEN recency_days <= 60 THEN 'Recently active'
            WHEN frequency >= 5 THEN 'Previously frequent'
            ELSE 'At risk / low activity' END AS rfm_segment
    FROM customer_rfm
)
SELECT rfm_segment, COUNT(*) AS customer_count
FROM scored GROUP BY rfm_segment
ORDER BY customer_count DESC;

-- g) Month-on-month transaction value movement using CTE, CASE and LAG.
WITH monthly_value AS (
    SELECT strftime('%Y-%m', txn_date) AS month, SUM(amount) AS transaction_value
    FROM transactions GROUP BY strftime('%Y-%m', txn_date)
),
lagged AS (
    SELECT month, transaction_value,
           LAG(transaction_value) OVER (ORDER BY month) AS previous_month_value
    FROM monthly_value
),
classified AS (
    SELECT month, transaction_value, previous_month_value,
       CASE WHEN previous_month_value IS NULL THEN 'No prior month'
            WHEN transaction_value > previous_month_value THEN 'Growth'
            WHEN transaction_value < previous_month_value THEN 'Decline'
            ELSE 'Flat' END AS growth_status
    FROM lagged
)
SELECT month, ROUND(transaction_value, 2) AS transaction_value_kes,
       ROUND(previous_month_value, 2) AS previous_month_value_kes,
       ROUND(100.0 * (transaction_value - previous_month_value) / NULLIF(previous_month_value, 0), 2) AS mom_change_pct,
       growth_status
FROM classified ORDER BY month;

-- h) Month-on-month monthly active user movement using CTE, CASE and LAG.
WITH monthly_users AS (
    SELECT strftime('%Y-%m', txn_date) AS month,
           COUNT(DISTINCT user_id) AS monthly_active_users
    FROM transactions GROUP BY strftime('%Y-%m', txn_date)
),
lagged AS (
    SELECT month, monthly_active_users,
           LAG(monthly_active_users) OVER (ORDER BY month) AS previous_month_active_users
    FROM monthly_users
),
classified AS (
    SELECT month, monthly_active_users, previous_month_active_users,
       CASE WHEN previous_month_active_users IS NULL THEN 'No prior month'
            WHEN monthly_active_users > previous_month_active_users THEN 'Growth'
            WHEN monthly_active_users < previous_month_active_users THEN 'Decline'
            ELSE 'Flat' END AS activity_status
    FROM lagged
)
SELECT month, monthly_active_users, previous_month_active_users,
       monthly_active_users - previous_month_active_users AS mom_user_change,
       activity_status
FROM classified ORDER BY month;
