WITH repeat_buyers AS (
    SELECT c.customer_unique_id,
           t.product_category_name_english AS category,
           COUNT(DISTINCT oi.order_id) AS orders_in_category
    FROM olist_order_items_dataset AS oi
    INNER JOIN olist_orders_dataset AS o
        ON oi.order_id = o.order_id
    INNER JOIN olist_customers_dataset AS c
        ON o.customer_id = c.customer_id
    LEFT JOIN olist_products_dataset AS p
        ON oi.product_id = p.product_id
    LEFT JOIN product_category_name_translation AS t
        ON p.product_category_name = t.product_category_name
    WHERE o.order_status = 'delivered'
      AND t.product_category_name_english IS NOT NULL
    GROUP BY c.customer_unique_id, category
    HAVING COUNT(DISTINCT oi.order_id) > 1
)
SELECT category,
       COUNT(*) AS repeat_buyers
FROM repeat_buyers
GROUP BY category
ORDER BY repeat_buyers DESC
LIMIT 10;
