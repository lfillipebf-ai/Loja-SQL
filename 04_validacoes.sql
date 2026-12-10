-- =====================================================
-- TESTES DE INTEGRIDADE E CONSISTENCIA DO DATASET
-- Executado automaticamente pelo GitHub Actions.
-- =====================================================
USE loja_ecommerce;

DELIMITER //

CREATE PROCEDURE validar_loja_ecommerce()
BEGIN
    IF (SELECT COUNT(*) FROM categoria) <> 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inesperada de categorias';
    END IF;
    IF (SELECT COUNT(*) FROM produto) <> 15 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inesperada de produtos';
    END IF;
    IF (SELECT COUNT(*) FROM cliente) <> 11 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inesperada de clientes';
    END IF;
    IF (SELECT COUNT(*) FROM endereco) <> 10 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inesperada de enderecos';
    END IF;
    IF (SELECT COUNT(*) FROM pedido) <> 16 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inesperada de pedidos';
    END IF;
    IF (SELECT COUNT(*) FROM pagamento) <> 16 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inesperada de pagamentos';
    END IF;
    IF (SELECT COUNT(*) FROM item_pedido) <> 23 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inesperada de itens de pedido';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM pedido p
        INNER JOIN (
            SELECT id_pedido, SUM(quantidade * preco_unitario) AS total_itens
            FROM item_pedido
            GROUP BY id_pedido
        ) i ON i.id_pedido = p.id_pedido
        WHERE p.valor_total <> i.total_itens
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Existe pedido com total diferente da soma dos itens';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM pagamento pg
        INNER JOIN pedido p ON p.id_pedido = pg.id_pedido
        WHERE pg.valor <> p.valor_total
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Existe pagamento com valor diferente do pedido';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM pedido p
        LEFT JOIN item_pedido i ON i.id_pedido = p.id_pedido
        WHERE i.id_pedido IS NULL
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Existe pedido sem itens';
    END IF;

    IF (SELECT COUNT(*) FROM endereco e
        LEFT JOIN cliente c ON c.id_cliente = e.id_cliente
        WHERE c.id_cliente IS NULL) <> 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Existe endereco sem cliente valido';
    END IF;

    IF (SELECT COUNT(*) FROM cliente c
        LEFT JOIN pedido p ON p.id_cliente = c.id_cliente
        WHERE p.id_pedido IS NULL) <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dataset deveria conter cliente sem pedido para testar LEFT JOIN';
    END IF;

    IF (SELECT COUNT(*) FROM pagamento WHERE status = 'aprovado') <> 12 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inesperada de pagamentos aprovados';
    END IF;

    IF (SELECT ROUND(SUM(valor), 2) FROM pagamento WHERE status = 'aprovado') <> 13206.30 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Faturamento aprovado inesperado no dataset';
    END IF;

    IF (SELECT COUNT(*)
        FROM produto pr
        WHERE NOT EXISTS (
            SELECT 1
            FROM item_pedido ip
            INNER JOIN pedido p ON p.id_pedido = ip.id_pedido
            INNER JOIN pagamento pg ON pg.id_pedido = p.id_pedido
            WHERE ip.id_produto = pr.id_produto
              AND p.status <> 'cancelado'
              AND pg.status = 'aprovado'
        )) <> 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantidade inesperada de produtos sem venda aprovada';
    END IF;

    IF (SELECT COUNT(*) FROM pagamento WHERE status = 'recusado') <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dataset deve conter um pagamento recusado';
    END IF;
    IF (SELECT COUNT(*) FROM pagamento WHERE status = 'pendente') <> 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dataset deve conter tres pagamentos pendentes';
    END IF;
END//

DELIMITER ;

CALL validar_loja_ecommerce();
DROP PROCEDURE validar_loja_ecommerce;
SELECT 'Validacoes de integridade concluidas com sucesso.' AS resultado;
