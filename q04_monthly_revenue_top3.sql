WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_purchase_timestamp) AS month,
           t.product_category_name_english AS category,
           SUM(oi.price) AS revenue
    FROM olist_order_items_dataset AS oi
    LEFT JOIN olist_products_dataset AS p
        ON oi.product_id = p.product_id
    LEFT JOIN product_category_name_translation AS t
        ON p.product_category_name = t.product_category_name
    INNER JOIN olist_orders_dataset AS o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month, category
),
top3 AS (
    SELECT category
    FROM monthly
    GROUP BY category
    ORDER BY SUM(revenue) DESC
    LIMIT 3
)
SELECT month, category, revenue
FROM monthly
WHERE category IN (SELECT category FROM top3)
ORDER BY category, month;
