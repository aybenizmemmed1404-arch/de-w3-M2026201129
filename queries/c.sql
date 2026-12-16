WITH monthly_sales AS (
    SELECT
        branch,
        d.year,
        d.month,
        SUM(f.quantity * i.price) AS revenue
    FROM fact_events f
    JOIN dim_date d ON f.event_date = d.date
    JOIN dim_item i ON f.item_id = i.item_id
    GROUP BY branch, d.year, d.month
),
growth AS (
    SELECT
        branch, year, month, revenue,
        LAG(revenue) OVER (PARTITION BY branch ORDER BY year, month) AS prev_revenue
    FROM monthly_sales
)
SELECT
    branch, year, month, revenue, prev_revenue,
    ROUND(((revenue - prev_revenue) / NULLIF(prev_revenue, 0) * 100), 2) AS growth_pct
FROM growth;
