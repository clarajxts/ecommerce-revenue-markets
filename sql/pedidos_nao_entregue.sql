-- Aprofunda a comparação entre os pedidos em andamento (processing/shipped)
-- e os pedidos cancelados/reembolsados (cancelled/refunded).

-- Essa consulta foi usada para saber a participação de cada parte no total
-- da receita bruta.

WITH totais_gerais AS (
    SELECT
        COUNT(*) AS total_pedidos_geral,
        SUM(order_total) AS receita_bruta_geral
    FROM sample_ecommerce_orders
)
SELECT
    CASE
        WHEN status IN ('processing', 'shipped') THEN 'em_andamento (processing/shipped)'
        WHEN status IN ('cancelled', 'refunded') THEN 'perdido (cancelled/refunded)'
    END AS subgrupo_nao_delivered,
    COUNT(*) AS qtd_pedidos,
    ROUND(COUNT(*) * 100.0 / t.total_pedidos_geral, 2) AS pct_pedidos_total,
    ROUND(SUM(order_total), 2) AS valor_total,
    ROUND(SUM(order_total) * 100.0 / t.receita_bruta_geral, 2) AS pct_receita_total
FROM sample_ecommerce_orders
CROSS JOIN totais_gerais t
WHERE status != 'delivered'
GROUP BY 1, t.total_pedidos_geral, t.receita_bruta_geral
ORDER BY valor_total DESC;