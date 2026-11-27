WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.city,
        SUM(p.amount) AS total_successful_payment
    FROM ecommerce_analytics_v2.customers AS c
    JOIN ecommerce_analytics_v2.orders AS o
        ON c.customer_id = o.customer_id
    JOIN ecommerce_analytics_v2.payments AS p
        ON o.order_id = p.order_id
    WHERE p.payment_status = 'paid'
    GROUP BY
        c.customer_id,
        c.customer_name,
        c.city
),
ranked_customers AS (
    SELECT
        customer_id,
        customer_name,
        city,
        total_successful_payment,
        RANK() OVER (
            PARTITION BY city
            ORDER BY total_successful_payment DESC
        ) AS city_rank
    FROM customer_spending
)
SELECT
    city,
    customer_id,
    customer_name,
    total_successful_payment,
    city_rank
FROM ranked_customers
WHERE city_rank <= 3
ORDER BY city, city_rank;

