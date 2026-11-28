# Evolução da Receita Realizada por Mercado (E-commerce 2025)

Este projeto investiga uma base de pedidos de e-commerce (`sample-ecommerce-orders`) com o objetivo de acompanhar a dinâmica comercial entre oito mercados (países) ao longo de 2025 (com valores em **USD**), avaliando a evolução da receita realizada e o impacto dos status de pedidos nos resultados.

A análise foi estruturada para responder a perguntas centrais de negócio:
- Como evoluiu mensalmente a receita realizada (`status = 'delivered'`, em **USD**) nos oito mercados entre janeiro e dezembro de 2025?
- Qual o peso de pedidos ainda não entregues (`processing` ou `shipped`) e de pedidos cancelados/reembolsados (`cancelled` ou `refunded`) na leitura dos resultados?

## Recursos Técnicos

- **Dicionário de Dados e Auditoria Inicial:** Uso da documentação prévia do dataset (tipos de dados, valores nulos e distintos) combinada com checagens confirmatórias no SQL para validar a granularidade em nível de pedido antes das agregações.
- **SQL e DuckDB (`Duck UI`):** Execução direta de consultas analíticas sobre o `.csv`, utilizando:
  - **CTEs (`WITH ... AS`) e `CROSS JOIN`:** Organização de etapas de cálculo (como totais gerais vs. recortes por status) para manter as consultas legíveis e modulares.
  - **Funções de Janela (`LAG` com `PARTITION BY` e `ORDER BY`):** Cálculo da receita do mês anterior por país para medir variações absolutas e percentuais mês a mês.
  - **Agregação Condicional (`CASE WHEN`):** Segmentação dos status em blocos analíticos (`delivered`, `em_andamento` e `perdido`).
  - **Tratamento Numérico e Temporal (`DATE_TRUNC`, `NULLIF`, `ABS`, `ROUND`):** Agrupamento mensal, proteção contra divisão por zero, filtragem de oscilações acima de 20% em módulo e padronização das casas decimais.
- **Excel para Consolidação e Consulta por Mercado:** Os arquivos `.csv` exportados do DuckDB foram organizados na planilha `analise_mercados_2025.xlsx` em três abas de dados tratados e uma quarta aba de relatório focada em visualização e consulta rápida por país:
  - **Normalização numérica e de moeda:** conversão de separadores decimais (ponto para vírgula), padronização dos valores em **USD** e tipagem adequada de números e datas.
  - **Ajuste de percentuais e notas metodológicas:** conversão da escala percentual para o formato nativo de porcentagem do Excel sem alterar os valores de origem, mantendo janeiro de 2025 em branco (sem mês anterior na base) e registrando nota sobre o total de `100,01%` na distribuição de pedidos devido ao arredondamento de duas casas decimais.
  - **Relatório interativo por país:** seleção de mercado via validação de dados, atualização mensal da receita realizada via `SOMASES`, identificação de maior e menor receita mensal com seus respectivos meses (`MÁXIMO`, `MÍNIMO`, `ÍNDICE` e `CORRESP`), total e participação na receita, acompanhados de gráfico de linhas para leitura visual.
- **Git:** Versionamento do projeto no GitHub.

## Regras Implementadas

- **Receita Bruta e Receita Realizada:** Entende-se como **Receita Bruta** o total da base `SUM(order_total)`, que mede o valor bruto dos pedidos. Enquanto isso, o recorte `status = 'delivered'` mede a **Receita Realizada** (descontando `processing`, `shipped`, `cancelled` e `refunded`).
- **Indicador principal de evolução adotado:** Receita realizada.
- **Período:** Janeiro a dezembro de 2025, analisado mensalmente.
- **Contexto:** Análise retrospectiva realizada em 2026.

## Estrutura da Base e Granularidade

A análise parte de uma base única em formato `.csv` (`sample-ecommerce-orders`) com **granularidade em nível de pedido**, mantendo os registros organizados por pedido em 2025.

Por se tratar de uma tabela única desnormalizada (em vez de um modelo dimensional multi-tabela), atributos descritivos e informações de contexto, como mercado (`country`), categoria (`product_category`), SKU e dados do cliente (como `customer_email`), coexistem na mesma estrutura dos valores do pedido (`order_total`).

## Validação e Auditoria de Dados

A etapa exploratória no DuckDB priorizou entender o comportamento real dos campos antes de consolidar os indicadores:

- **Limitação da métrica de receita**: A receita bruta `SUM(order_total)` não reflete isoladamente a receita efetivamente concluída, pois 28,94% do valor total da base não está em `delivered` (19,85% em `processing`/`shipped` e 9,09% em `cancelled`/`refunded`). Além disso, o cálculo documentado pelo dataset para a composição dos valores da coluna `order_total` não inclui custos como taxas ou impostos. Ou seja, `order_total` **não representa** a receita líquida do ecommerce. 
- **Cobertura temporal da base:** Como a cobertura temporal da base é iniciada em janeiro de 2025, não há histórico de dezembro de 2024 para comparação mês a mês via `LAG`. Motivo pelo qual fevereiro marca o início da série de variação mensal.
- **Salto em fevereiro e crescimento de volume de pedidos:** Janeiro é o mês em que se observa um volume reduzido de pedidos (823 pedidos) comparado a todos os meses seguintes. Em fevereiro, o total de pedidos salta para mais de 1 mil, momento em que o ecommerce demonstra tração, crescendo ainda mais nos próximos meses.

## Principais Descobertas e Impacto de Negócio

- **Suécia como a maior oscilação:** Nenhum dos mercados apresentou quedas mensais superiores a 20%, com exceção da Suécia, que oscilou acima de 20 pontos percentuais em 7 meses do ano e registrou retrações em abril (-23,8%) e junho (-28,7%). A Suécia também representa a menor receita realizada total de 2025.
- **Mercados de maior receita:** Os Estados Unidos lideram o ranking com mais de USD 2 milhões de receita, seguido do Reino Unido (com mais de USD 900 mil) e Alemanha (com mais de USD 700 mil). Os mercados que lideram o total de receita realizada no ano são também aqueles que menos oscilaram acima de 20% em 2025. Os EUA e o Reino Unido oscilaram 4 vezes, enquanto a Alemanha oscilou 3 vezes. Entretanto, todas essas oscilações foram de crescimento.
- **Pedidos entregues:** Dos 50 mil pedidos de 2025, 71,16% dos pedidos foram entregues (35.579 pedidos, equivalentes a 71,06% da receita bruta, ou USD 6,65 milhões), enquanto 28,84% não constam como entregues.
- **Pedidos não entregues:** Pedidos em `processing` ou `shipped` somam 9.858 pedidos (19,72% do volume de pedidos e 19,85% da receita, acima de USD 1 milhão), superando o bloco de `cancelled` ou `refunded`, que soma 4.563 pedidos (9,13% do volume e 9,09% da receita, acima de USD 850 mil).
- **Análise das porcentagens de receita:** Em todos os recortes, os percentuais de pedidos e de receita ficam muito próximos, indicando ticket médio homogêneo entre pedidos entregues, em andamento e cancelados/reembolsados.

## Relatório no Excel

A aba de relatório consolida a seleção por país com a evolução mensal da receita realizada (`delivered`, em **USD**), participação na receita, total anual e os meses de maior e menor receita:

![Preview do Relatório no Excel](assets/img/relatorio_excel.png)

## Estrutura do Repositório

- `data/` --- Conjunto de dados brutos utilizados na análise.
- `data/processed/` --- CSVs gerados pelo SQL para alimentar o Excel.
- `assets/img/` --- Captura de tela da planilha Excel finalizada.
- `sql/` --- Consultas SQL.
- `analise_mercados_2025.xlsx` --- Arquivo do Excel.

#### **Fonte dos Dados:** [Dataset original](https://cotera.co/datasets/library/sample-ecommerce-orders)