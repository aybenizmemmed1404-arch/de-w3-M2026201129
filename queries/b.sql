WITH item_monthly_sales AS (
    SELECT
        d.year,
        d.month,
        i.title,
        SUM(f.quantity) AS total_qty,
        DENSE_RANK() OVER(PARTITION BY d.year, d.month ORDER BY SUM(f.quantity) DESC) AS rnk
    FROM fact_events f
    JOIN dim_date d ON f.event_date = d.date
    JOIN dim_item i ON f.item_id = i.item_id
    GROUP BY d.year, d.month, i.title
)
SELECT * FROM item_monthly_sales WHERE rnk <= 3 ORDER BY year, month, rnk;
