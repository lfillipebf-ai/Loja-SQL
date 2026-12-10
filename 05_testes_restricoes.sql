-- =====================================================
-- TESTES NEGATIVOS DAS RESTRICOES DO BANCO
-- Execute depois dos scripts 01 e 02.
-- Cada operacao invalida deve ser rejeitada pelo MySQL.
-- =====================================================
USE loja_ecommerce;

DELIMITER //

CREATE PROCEDURE validar_restricoes_negativas()
BEGIN
    DECLARE rejeitado BOOLEAN DEFAULT FALSE;

    START TRANSACTION;

    SAVEPOINT teste_preco_negativo;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejeitado = TRUE;
        INSERT INTO produto (nome, preco, estoque, id_categoria)
        VALUES ('Teste invalido - preco', -1.00, 1, 1);
    END;
    ROLLBACK TO SAVEPOINT teste_preco_negativo;
    IF rejeitado = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHECK de preco negativo nao foi aplicado';
    END IF;

    SET rejeitado = FALSE;
    SAVEPOINT teste_estoque_negativo;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejeitado = TRUE;
        INSERT INTO produto (nome, preco, estoque, id_categoria)
        VALUES ('Teste invalido - estoque', 10.00, -1, 1);
    END;
    ROLLBACK TO SAVEPOINT teste_estoque_negativo;
    IF rejeitado = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHECK de estoque negativo nao foi aplicado';
    END IF;

    SET rejeitado = FALSE;
    SAVEPOINT teste_quantidade;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejeitado = TRUE;
        INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario)
        VALUES (1, 11, 0, 10.00);
    END;
    ROLLBACK TO SAVEPOINT teste_quantidade;
    IF rejeitado = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHECK de quantidade nao positiva nao foi aplicado';
    END IF;

    SET rejeitado = FALSE;
    SAVEPOINT teste_cpf;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejeitado = TRUE;
        INSERT INTO cliente (cpf, nome, email)
        VALUES ('ABC12345678', 'Cliente Invalido', 'cpf.invalido@example.com');
    END;
    ROLLBACK TO SAVEPOINT teste_cpf;
    IF rejeitado = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHECK de formato do CPF nao foi aplicado';
    END IF;

    SET rejeitado = FALSE;
    SAVEPOINT teste_cep;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejeitado = TRUE;
        INSERT INTO endereco (id_cliente, rua, numero, bairro, cidade, estado, cep)
        VALUES (1, 'Rua Teste', '1', 'Centro', 'Niteroi', 'RJ', 'CEP-INVALIDO');
    END;
    ROLLBACK TO SAVEPOINT teste_cep;
    IF rejeitado = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CHECK de formato do CEP nao foi aplicado';
    END IF;

    SET rejeitado = FALSE;
    SAVEPOINT teste_categoria_duplicada;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejeitado = TRUE;
        INSERT INTO categoria (nome) VALUES ('Eletronicos');
    END;
    ROLLBACK TO SAVEPOINT teste_categoria_duplicada;
    IF rejeitado = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Restricao UNIQUE de categoria nao foi aplicada';
    END IF;

    SET rejeitado = FALSE;
    SAVEPOINT teste_chave_estrangeira;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejeitado = TRUE;
        INSERT INTO produto (nome, preco, estoque, id_categoria)
        VALUES ('Teste invalido - categoria', 10.00, 1, 999999);
    END;
    ROLLBACK TO SAVEPOINT teste_chave_estrangeira;
    IF rejeitado = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chave estrangeira de produto nao foi aplicada';
    END IF;

    SET rejeitado = FALSE;
    SAVEPOINT teste_pagamento_duplicado;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejeitado = TRUE;
        INSERT INTO pagamento (id_pedido, forma, valor, status)
        VALUES (1, 'pix', 2199.80, 'aprovado');
    END;
    ROLLBACK TO SAVEPOINT teste_pagamento_duplicado;
    IF rejeitado = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Restricao de um pagamento por pedido nao foi aplicada';
    END IF;

    SET rejeitado = FALSE;
    SAVEPOINT teste_exclusao_referenciada;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rejeitado = TRUE;
        DELETE FROM cliente WHERE id_cliente = 1;
    END;
    ROLLBACK TO SAVEPOINT teste_exclusao_referenciada;
    IF rejeitado = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Restricao de exclusao de cliente referenciado nao foi aplicada';
    END IF;

    COMMIT;
END//

DELIMITER ;

CALL validar_restricoes_negativas();
DROP PROCEDURE validar_restricoes_negativas;

SELECT 'Todos os testes negativos foram rejeitados corretamente.' AS resultado;
