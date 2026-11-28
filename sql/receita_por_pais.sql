-- Mostra o total acumulado da receita delivered em cada país no ano.

-- Essa consulta foi usada para definir o ranking dos países com maior receita total
-- delivered.

SELECT
    country,
    ROUND(SUM(order_total), 2) AS receita_total_delivered
FROM sample_ecommerce_orders
WHERE status = 'delivered'
GROUP BY country
ORDER BY receita_total_delivered DESC;