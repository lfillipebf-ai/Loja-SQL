-- =====================================================
-- CONSULTAS ANALITICAS E RELATORIOS
-- Execute depois dos scripts 01 e 02.
-- Receita considera somente pagamentos aprovados.
-- =====================================================
USE loja_ecommerce;

-- 1. Catalogo de produtos com categoria
SELECT p.id_produto, p.nome AS produto, p.preco, p.estoque,
       c.nome AS categoria
FROM produto p
INNER JOIN categoria c ON c.id_categoria = p.id_categoria
ORDER BY c.nome, p.nome;

-- 2. Produtos com estoque baixo
SELECT nome, estoque, preco
FROM produto
WHERE estoque < 30
ORDER BY estoque, nome;

-- 3. Pedidos com cliente e status
SELECT p.id_pedido, c.nome AS cliente, p.data_pedido,
       p.status, p.valor_total
FROM pedido p
INNER JOIN cliente c ON c.id_cliente = p.id_cliente
ORDER BY p.data_pedido DESC;

-- 4. Itens e subtotais de um pedido
SELECT p.id_pedido, c.nome AS cliente, pr.nome AS produto,
       ip.quantidade, ip.preco_unitario,
       ip.quantidade * ip.preco_unitario AS subtotal
FROM pedido p
INNER JOIN cliente c ON c.id_cliente = p.id_cliente
INNER JOIN item_pedido ip ON ip.id_pedido = p.id_pedido
INNER JOIN produto pr ON pr.id_produto = ip.id_produto
WHERE p.id_pedido = 1;

-- 5. Total de pedidos e valor comprado por cliente (inclui quem nao comprou)
SELECT c.id_cliente, c.nome,
       COUNT(DISTINCT p.id_pedido) AS total_pedidos,
       COALESCE(SUM(CASE WHEN pg.status = 'aprovado'
                         THEN pg.valor ELSE 0 END), 0) AS total_compras
FROM cliente c
LEFT JOIN pedido p ON p.id_cliente = c.id_cliente
LEFT JOIN pagamento pg ON pg.id_pedido = p.id_pedido
GROUP BY c.id_cliente, c.nome
ORDER BY total_compras DESC;

-- 6. Produtos vendidos: somente pedidos nao cancelados com pagamento aprovado
SELECT pr.nome AS produto, SUM(ip.quantidade) AS unidades_vendidas,
       SUM(ip.quantidade * ip.preco_unitario) AS valor_itens
FROM item_pedido ip
INNER JOIN produto pr ON pr.id_produto = ip.id_produto
INNER JOIN pedido p ON p.id_pedido = ip.id_pedido
INNER JOIN pagamento pg ON pg.id_pedido = p.id_pedido
WHERE p.status <> 'cancelado' AND pg.status = 'aprovado'
GROUP BY pr.id_produto, pr.nome
ORDER BY unidades_vendidas DESC, valor_itens DESC;

-- 7. Valor dos itens por categoria, excluindo pedidos cancelados
SELECT c.nome AS categoria,
       SUM(ip.quantidade * ip.preco_unitario) AS valor_itens
FROM item_pedido ip
INNER JOIN pedido p ON p.id_pedido = ip.id_pedido
INNER JOIN produto pr ON pr.id_produto = ip.id_produto
INNER JOIN categoria c ON c.id_categoria = pr.id_categoria
WHERE p.status <> 'cancelado'
GROUP BY c.id_categoria, c.nome
ORDER BY valor_itens DESC;

-- 8. Pagamentos PIX aprovados (nao inclui pendentes/recusados)
SELECT pg.id_pedido, c.nome AS cliente, pg.forma,
       pg.valor, pg.data_pagamento
FROM pagamento pg
INNER JOIN pedido p ON p.id_pedido = pg.id_pedido
INNER JOIN cliente c ON c.id_cliente = p.id_cliente
WHERE pg.forma = 'pix' AND pg.status = 'aprovado'
ORDER BY pg.data_pagamento DESC;

-- 9. Clientes que ainda nao fizeram pedidos
SELECT c.id_cliente, c.nome, c.email
FROM cliente c
LEFT JOIN pedido p ON p.id_cliente = c.id_cliente
WHERE p.id_pedido IS NULL;

-- 10. Faturamento recebido em novembro de 2025
SELECT COALESCE(SUM(valor), 0) AS faturamento_novembro
FROM pagamento
WHERE status = 'aprovado'
  AND data_pagamento >= '2025-11-01'
  AND data_pagamento < '2025-12-01';

-- 11. Produto mais caro
SELECT nome, preco
FROM produto
ORDER BY preco DESC, nome
LIMIT 1;

-- 12. Quantidade de produtos por categoria (inclui categorias vazias)
SELECT c.nome AS categoria, COUNT(p.id_produto) AS quantidade_produtos
FROM categoria c
LEFT JOIN produto p ON p.id_categoria = c.id_categoria
GROUP BY c.id_categoria, c.nome
ORDER BY quantidade_produtos DESC, c.nome;

-- 13. Valor medio dos pedidos nao cancelados (inclui pedidos pendentes)
SELECT ROUND(AVG(valor_total), 2) AS valor_medio_pedido
FROM pedido
WHERE status <> 'cancelado';

-- 14. Receita recebida por mes
SELECT DATE_FORMAT(data_pagamento, '%Y-%m') AS mes,
       SUM(valor) AS receita_recebida
FROM pagamento
WHERE status = 'aprovado'
GROUP BY DATE_FORMAT(data_pagamento, '%Y-%m')
ORDER BY mes;

-- 15. Formas de pagamento por quantidade e valor aprovado
SELECT forma, COUNT(*) AS pagamentos_aprovados,
       SUM(valor) AS valor_recebido
FROM pagamento
WHERE status = 'aprovado'
GROUP BY forma
ORDER BY valor_recebido DESC;

-- 16. Pedidos sem pagamento aprovado
SELECT p.id_pedido, c.nome AS cliente, p.status AS status_pedido,
       pg.status AS status_pagamento, pg.valor
FROM pedido p
INNER JOIN cliente c ON c.id_cliente = p.id_cliente
LEFT JOIN pagamento pg ON pg.id_pedido = p.id_pedido
WHERE pg.id_pagamento IS NULL OR pg.status <> 'aprovado'
ORDER BY p.data_pedido;

-- 17. Valor financeiro do estoque por categoria
SELECT c.nome AS categoria,
       SUM(pr.estoque * pr.preco) AS valor_em_estoque
FROM categoria c
INNER JOIN produto pr ON pr.id_categoria = c.id_categoria
GROUP BY c.id_categoria, c.nome
ORDER BY valor_em_estoque DESC;

-- 18. Clientes com mais de um pedido nao cancelado
SELECT c.nome, COUNT(p.id_pedido) AS quantidade_pedidos,
       SUM(p.valor_total) AS valor_total_pedidos
FROM cliente c
INNER JOIN pedido p ON p.id_cliente = c.id_cliente
WHERE p.status <> 'cancelado'
GROUP BY c.id_cliente, c.nome
HAVING COUNT(p.id_pedido) > 1
ORDER BY quantidade_pedidos DESC, valor_total_pedidos DESC;

-- 19. Ticket medio efetivamente recebido (somente pagamentos aprovados)
SELECT
    COUNT(*) AS quantidade_pagamentos_aprovados,
    COALESCE(ROUND(AVG(valor), 2), 0) AS ticket_medio_recebido
FROM pagamento
WHERE status = 'aprovado';

-- 20. Produtos sem venda com pagamento aprovado
SELECT pr.id_produto, pr.nome AS produto, pr.estoque
FROM produto pr
WHERE NOT EXISTS (
    SELECT 1
    FROM item_pedido ip
    INNER JOIN pedido p ON p.id_pedido = ip.id_pedido
    INNER JOIN pagamento pg ON pg.id_pedido = p.id_pedido
    WHERE ip.id_produto = pr.id_produto
      AND p.status <> 'cancelado'
      AND pg.status = 'aprovado'
)
ORDER BY pr.nome;
