EXPLAIN ANALYZE
SELECT f.branch, SUM(f.quantity * i.price)
FROM fact_events f
JOIN dim_item i ON f.item_id = i.item_id
GROUP BY f.branch;
