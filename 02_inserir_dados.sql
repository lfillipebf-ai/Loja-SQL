-- =====================================================
-- DADOS FICTICIOS DE DEMONSTRACAO
-- Execute depois de 01_criar_tabelas.sql.
-- =====================================================
USE loja_ecommerce;

INSERT INTO categoria (nome, descricao) VALUES
('Eletronicos', 'Smartphones, notebooks, tablets e acessorios'),
('Roupas', 'Camisetas, calcas, vestidos e calcados'),
('Livros', 'Livros fisicos e digitais de todos os generos'),
('Esportes', 'Equipamentos e roupas para pratica esportiva'),
('Casa e Jardim', 'Moveis, decoracao e utensilios domesticos');

INSERT INTO produto (nome, descricao, preco, estoque, id_categoria) VALUES
('Smartphone Galaxy A54', 'Tela 6.4, 128GB, Camera 50MP', 1899.90, 50, 1),
('Notebook Dell Inspiron', 'Intel i5, 8GB RAM, SSD 256GB', 3499.00, 20, 1),
('Fone Bluetooth JBL', 'Som premium, 30h de bateria', 299.90, 100, 1),
('Camiseta Basica Branca', '100% algodao, tamanhos P ao GG', 49.90, 200, 2),
('Tenis Nike Air Max', 'Conforto e estilo para o dia a dia', 599.90, 30, 2),
('Clean Code', 'Robert C. Martin - Boas praticas de dev', 89.90, 40, 3),
('O Poder do Habito', 'Charles Duhigg - Bestseller mundial', 54.90, 60, 3),
('Bola de Futebol Nike', 'Campo oficial, tamanho 5', 149.90, 25, 4),
('Tapete de Yoga', 'Antiderrapante, 6mm de espessura', 79.90, 80, 4),
('Luminaria de Mesa LED', 'Luz regulavel, USB, ideal para estudos', 99.90, 45, 5),
('Teclado Mecanico', 'Teclado USB ABNT2', 219.90, 35, 1),
('Mouse sem Fio', 'Mouse optico sem fio', 79.90, 70, 1),
('Calca Jeans', 'Calca jeans tradicional', 129.90, 55, 2),
('Livro SQL na Pratica', 'Introducao a consultas e modelagem', 74.90, 28, 3),
('Garrafa Termica', 'Garrafa inox 750ml', 59.90, 90, 5);

INSERT INTO cliente (cpf, nome, email, telefone) VALUES
('12345678901', 'Lucas Almeida', 'lucas.almeida@example.com', '21999990001'),
('23456789012', 'Ana Lima', 'ana.lima@example.com', '21999990002'),
('34567890123', 'Carlos Souza', 'carlos.souza@example.com', '21999990003'),
('45678901234', 'Mariana Costa', 'mariana.costa@example.com', '21999990004'),
('56789012345', 'Pedro Alves', 'pedro.alves@example.com', '21999990005'),
('67890123456', 'Julia Martins', 'julia@example.com', '21999990006'),
('78901234567', 'Rafael Oliveira', 'rafael@example.com', '21999990007'),
('89012345678', 'Beatriz Santos', 'beatriz@example.com', '21999990008'),
('90123456789', 'Thiago Rocha', 'thiago@example.com', '21999990009'),
('01234567890', 'Camila Ferreira', 'camila@example.com', '21999990010'),
('11234567890', 'Marcos Ribeiro', 'marcos@example.com', '21999990011');

INSERT INTO endereco (id_cliente, rua, numero, bairro, cidade, estado, cep) VALUES
(1, 'Rua das Flores', '123', 'Centro', 'Niteroi', 'RJ', '24020000'),
(2, 'Av. Brasil', '456', 'Meier', 'Rio de Janeiro', 'RJ', '20950000'),
(3, 'Rua XV de Novembro', '789', 'Centro', 'Curitiba', 'PR', '80020310'),
(4, 'Rua Augusta', '321', 'Consolacao', 'Sao Paulo', 'SP', '01305000'),
(5, 'Av. Boa Viagem', '654', 'Boa Viagem', 'Recife', 'PE', '51011000'),
(6, 'Rua A', '10', 'Centro', 'Niteroi', 'RJ', '24020001'),
(7, 'Rua B', '20', 'Icarai', 'Niteroi', 'RJ', '24230001'),
(8, 'Rua C', '30', 'Botafogo', 'Rio de Janeiro', 'RJ', '22250001'),
(9, 'Rua D', '40', 'Tijuca', 'Rio de Janeiro', 'RJ', '20510001'),
(10, 'Rua E', '50', 'Centro', 'Sao Paulo', 'SP', '01000001');

INSERT INTO pedido (id_cliente, data_pedido, status, valor_total) VALUES
(1, '2025-11-01 10:00:00', 'entregue', 2199.80),
(2, '2025-11-05 14:30:00', 'entregue', 144.80),
(3, '2025-11-10 09:15:00', 'enviado', 3598.80),
(4, '2025-11-15 16:45:00', 'pago', 599.90),
(5, '2025-11-20 11:00:00', 'pendente', 229.80),
(1, '2025-11-25 13:20:00', 'pago', 89.90),
(2, '2025-12-01 09:00:00', 'pago', 149.90),
(3, '2025-12-05 12:30:00', 'entregue', 189.70),
(4, '2025-12-10 15:10:00', 'pendente', 129.80),
(5, '2025-12-15 18:20:00', 'cancelado', 299.90),
(6, '2026-01-05 10:15:00', 'entregue', 1899.90),
(7, '2026-01-08 11:45:00', 'enviado', 599.90),
(8, '2026-01-10 13:00:00', 'pago', 3499.00),
(9, '2026-01-15 16:30:00', 'pendente', 89.90),
(10, '2026-01-20 09:40:00', 'pago', 99.90),
(1, '2026-01-25 14:00:00', 'entregue', 134.80);

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(1, 1, 1, 1899.90), (1, 3, 1, 299.90),
(2, 6, 1, 89.90), (2, 7, 1, 54.90),
(3, 2, 1, 3499.00), (3, 4, 2, 49.90),
(4, 5, 1, 599.90),
(5, 8, 1, 149.90), (5, 9, 1, 79.90),
(6, 6, 1, 89.90),
(7, 8, 1, 149.90),
(8, 6, 1, 89.90), (8, 4, 2, 49.90),
(9, 9, 1, 79.90), (9, 4, 1, 49.90),
(10, 3, 1, 299.90),
(11, 1, 1, 1899.90),
(12, 5, 1, 599.90),
(13, 2, 1, 3499.00),
(14, 6, 1, 89.90),
(15, 10, 1, 99.90),
(16, 9, 1, 79.90), (16, 7, 1, 54.90);

INSERT INTO pagamento (id_pedido, forma, data_pagamento, valor, status) VALUES
(1, 'cartao_credito', '2025-11-01 10:05:00', 2199.80, 'aprovado'),
(2, 'pix', '2025-11-05 14:31:00', 144.80, 'aprovado'),
(3, 'boleto', '2025-11-11 08:00:00', 3598.80, 'aprovado'),
(4, 'cartao_debito', '2025-11-15 16:46:00', 599.90, 'aprovado'),
(5, 'pix', NULL, 229.80, 'pendente'),
(6, 'pix', '2025-11-25 13:22:00', 89.90, 'aprovado'),
(7, 'pix', '2025-12-01 09:05:00', 149.90, 'aprovado'),
(8, 'cartao_credito', '2025-12-05 12:35:00', 189.70, 'aprovado'),
(9, 'boleto', NULL, 129.80, 'pendente'),
(10, 'cartao_debito', '2025-12-15 18:25:00', 299.90, 'recusado'),
(11, 'pix', '2026-01-05 10:20:00', 1899.90, 'aprovado'),
(12, 'cartao_credito', '2026-01-08 11:50:00', 599.90, 'aprovado'),
(13, 'boleto', '2026-01-10 13:10:00', 3499.00, 'aprovado'),
(14, 'pix', NULL, 89.90, 'pendente'),
(15, 'cartao_debito', '2026-01-20 09:45:00', 99.90, 'aprovado'),
(16, 'pix', '2026-01-25 14:05:00', 134.80, 'aprovado');
