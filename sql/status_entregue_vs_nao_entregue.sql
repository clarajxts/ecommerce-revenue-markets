-- Compara delivered contra tudo que ficou fora (nao_delivered) em quantidade
-- de pedidos e receita.

-- Essa consulta foi usada para comparar e analisar o volume e impacto dos pedidos
-- não entregues na receita total.

WITH totais_gerais AS (
    SELECT
        COUNT(*) AS total_pedidos_geral,
        SUM(order_total) AS receita_bruta_geral
    FROM sample_ecommerce_orders
),
por_bloco AS (
    SELECT
        CASE
            WHEN status = 'delivered' THEN 'delivered'
            ELSE 'nao_delivered'
        END AS bloco_status,
        COUNT(*) AS qtd_pedidos,
        SUM(order_total) AS valor_total
    FROM sample_ecommerce_orders
    GROUP BY 1
)
SELECT
    b.bloco_status,
    b.qtd_pedidos,
    ROUND(b.qtd_pedidos * 100.0 / t.total_pedidos_geral, 2) AS pct_pedidos,
    ROUND(b.valor_total, 2) AS valor_total,
    ROUND(b.valor_total * 100.0 / t.receita_bruta_geral, 2) AS pct_receita
FROM por_bloco b
CROSS JOIN totais_gerais t
ORDER BY b.valor_total DESC;