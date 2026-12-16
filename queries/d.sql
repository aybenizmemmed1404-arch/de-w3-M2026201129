SELECT i.item_id, i.title, i.category
FROM dim_item i
LEFT JOIN fact_events f ON i.item_id = f.item_id
WHERE f.item_id IS NULL;
