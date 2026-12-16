WITH monthly_revenue AS (
    SELECT
        d.year,
        d.month,
        f.branch,
        COUNT(f.event_id) AS event_count,
        SUM(f.quantity * i.price) AS total_revenue
    FROM fact_events f
    JOIN dim_date d ON f.event_date = d.date
    JOIN dim_item i ON f.item_id = i.item_id
    GROUP BY d.year, d.month, f.branch
)
SELECT * FROM monthly_revenue ORDER BY year, month, total_revenue DESC;
