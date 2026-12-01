WITH category_revenue AS (
    SELECT t.product_category_name_english AS category,
           SUM(oi.price) AS revenue
    FROM olist_order_items_dataset AS oi
    LEFT JOIN olist_products_dataset AS p
        ON oi.product_id = p.product_id
    LEFT JOIN product_category_name_translation AS t
        ON p.product_category_name = t.product_category_name
    INNER JOIN olist_orders_dataset AS o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY category
),
top5 AS (
    SELECT revenue
    FROM category_revenue
    ORDER BY revenue DESC
    LIMIT 5
)
SELECT (SELECT SUM(revenue) FROM top5) AS top5_revenue,
       (SELECT SUM(revenue) FROM category_revenue) AS total_revenue,
       ROUND(100.0 * (SELECT SUM(revenue) FROM top5)
             / (SELECT SUM(revenue) FROM category_revenue), 1) AS top5_share_pct;
