WITH customer_orders AS (
    SELECT c.customer_unique_id,
           COUNT(*) AS orders_placed
    FROM olist_orders_dataset AS o
    INNER JOIN olist_customers_dataset AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT (SELECT COUNT(*) FROM customer_orders WHERE orders_placed > 1) AS repeat_customers,
       (SELECT COUNT(*) FROM customer_orders) AS total_customers,
       ROUND(100.0 * (SELECT COUNT(*) FROM customer_orders WHERE orders_placed > 1)
             / (SELECT COUNT(*) FROM customer_orders), 1) AS repeat_pct;
