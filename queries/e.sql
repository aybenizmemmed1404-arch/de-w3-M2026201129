SELECT
    f.branch,
    SUM(f.quantity * i.price) AS scd2_revenue,
    SUM(CASE WHEN p.is_current = TRUE THEN f.quantity * i.price ELSE 0 END) AS scd1_revenue,
    SUM(f.quantity * i.price) - SUM(CASE WHEN p.is_current = TRUE THEN f.quantity * i.price ELSE 0 END) AS difference
FROM fact_events f
JOIN dim_item i ON f.item_id = i.item_id
JOIN dim_person p ON f.person_key = p.person_key
GROUP BY f.branch;
