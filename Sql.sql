WITH trx AS (
    SELECT
        ID_client,
        Id_check,
        DATE_TRUNC('month', date_new) AS month,
        SUM(Sum_payment) AS check_sum
    FROM transactions_info
    WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
    GROUP BY ID_client, Id_check, DATE_TRUNC('month', date_new)
),

monthly AS (
    SELECT
        ID_client,
        month,
        SUM(check_sum) AS monthly_sum,
        COUNT(DISTINCT Id_check) AS monthly_ops
    FROM trx
    GROUP BY ID_client, month
),

full_clients AS (
    SELECT ID_client
    FROM monthly
    GROUP BY ID_client
    HAVING COUNT(DISTINCT month) = 13
)

SELECT
    t.ID_client,
    AVG(t.check_sum) AS avg_check,
    COUNT(DISTINCT t.Id_check) AS total_ops,
    AVG(m.monthly_sum) AS avg_monthly_sum
FROM trx t
JOIN monthly m USING (ID_client)
JOIN full_clients f USING (ID_client)
GROUP BY t.ID_client;

SELECT
    DATE_TRUNC('month', date_new) AS month,

    AVG(Sum_payment) AS avg_check,

    COUNT(DISTINCT Id_check) / COUNT(DISTINCT DATE_TRUNC('month', date_new)) 
        AS avg_ops_per_month,

    COUNT(DISTINCT ID_client) AS clients_cnt,

    COUNT(Id_check) * 1.0 / SUM(COUNT(Id_check)) OVER () AS ops_share,

    SUM(Sum_payment) * 1.0 / SUM(SUM(Sum_payment)) OVER () AS sum_share

FROM transactions_info
GROUP BY month
ORDER BY month;

SELECT
    DATE_TRUNC('month', t.date_new) AS month,
    c.gender,

    COUNT(DISTINCT t.ID_client) AS clients_cnt,
    SUM(t.Sum_payment) AS total_sum,

    SUM(t.Sum_payment) * 1.0 
        / SUM(SUM(t.Sum_payment)) OVER (PARTITION BY DATE_TRUNC('month', t.date_new)) 
        AS share_sum

FROM transactions_info t
LEFT JOIN customer_info c
    ON t.ID_client = c.Id_client

GROUP BY month, c.gender
ORDER BY month;


SELECT
    CASE
        WHEN age IS NULL THEN 'NA'
        ELSE CONCAT(FLOOR(age/10)*10, '-', FLOOR(age/10)*10+9)
    END AS age_group,

    COUNT(DISTINCT t.ID_client) AS clients_cnt,
    COUNT(DISTINCT t.Id_check) AS ops_cnt,
    SUM(t.Sum_payment) AS total_sum

FROM transactions_info t
LEFT JOIN customer_info c
    ON t.ID_client = c.Id_client

GROUP BY age_group
ORDER BY age_group;

SELECT
    DATE_TRUNC('quarter', date_new) AS quarter,

    AVG(Sum_payment) AS avg_check,
    COUNT(DISTINCT Id_check) AS ops_cnt,
    SUM(Sum_payment) AS total_sum,

    SUM(Sum_payment) * 1.0 
        / SUM(SUM(Sum_payment)) OVER () AS share

FROM transactions_info
GROUP BY quarter
ORDER BY quarter;

