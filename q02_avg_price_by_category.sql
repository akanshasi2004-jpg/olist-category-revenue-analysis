SELECT t.product_category_name_english AS category,
       SUM(oi.price) AS revenue,
       COUNT(*) AS items_sold,
       ROUND(AVG(oi.price), 2) AS avg_price
FROM olist_order_items_dataset AS oi
LEFT JOIN olist_products_dataset AS p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation AS t
    ON p.product_category_name = t.product_category_name
INNER JOIN olist_orders_dataset AS o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;
