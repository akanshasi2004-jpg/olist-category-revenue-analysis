SELECT t.product_category_name_english AS category,
       SUM(oi.price) AS revenue,                                -- same as Q6
       COUNT(*) AS items_sold,                                  -- same as Q6
       ROUND(100.0 * AVG(CASE WHEN date(o.order_delivered_customer_date)
                                    > date(o.order_estimated_delivery_date)
                              THEN 1 ELSE 0 END), 1) AS late_pct  -- NEW: the late share
FROM olist_order_items_dataset AS oi
LEFT JOIN olist_products_dataset AS p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation AS t
    ON p.product_category_name = t.product_category_name
INNER JOIN olist_orders_dataset AS o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY category                                               -- one row per category
ORDER BY revenue DESC                                           -- replaces ORDER BY is_late DESC
LIMIT 10;
