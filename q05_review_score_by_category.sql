WITH order_scores AS (
    SELECT order_id,
           AVG(review_score) AS score
    FROM olist_order_reviews_dataset
    GROUP BY order_id
)
SELECT t.product_category_name_english AS category,
       SUM(oi.price) AS revenue,
       COUNT(*) AS items_sold,
       ROUND(AVG(s.score), 2) AS avg_score
FROM olist_order_items_dataset AS oi
LEFT JOIN olist_products_dataset AS p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation AS t
    ON p.product_category_name = t.product_category_name
INNER JOIN olist_orders_dataset AS o
    ON oi.order_id = o.order_id
LEFT JOIN order_scores AS s
    ON oi.order_id = s.order_id
WHERE o.order_status = 'delivered'
GROUP BY category
HAVING COUNT(*) >= 100
ORDER BY revenue DESC
LIMIT 10;
