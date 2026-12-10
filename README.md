# Loja SQL — Banco de Dados de E-commerce

![MySQL CI](https://github.com/lfillipebf-ai/Loja-SQL/actions/workflows/ci.yml/badge.svg)
![MySQL](https://img.shields.io/badge/MySQL-8.0%20%7C%208.4-4479A1?logo=mysql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Relational%20Database-blue)

Projeto de banco de dados relacional para uma loja virtual fictícia, desenvolvido em **MySQL**. O repositório demonstra modelagem de dados, integridade referencial, carga de dados, consultas analíticas e testes automatizados executados em diferentes versões do MySQL.

> Todos os dados são fictícios e destinados exclusivamente a demonstração e estudo.

## Visão geral

O banco representa o fluxo básico de um e-commerce: organização do catálogo, cadastro de clientes e endereços, criação de pedidos, registro de itens e acompanhamento de pagamentos.

| Indicador | Quantidade |
| --- | ---: |
| Tabelas relacionais | 7 |
| Categorias | 5 |
| Produtos | 15 |
| Clientes | 11 |
| Endereços | 10 |
| Pedidos | 16 |
| Itens de pedido | 23 |
| Consultas analíticas | 20 |
| Testes negativos de restrições | 9 |

## Modelo relacional

O esquema utiliza sete tabelas, com relacionamentos um-para-muitos e integridade garantida por chaves primárias, estrangeiras, restrições UNIQUE e CHECK.

~~~mermaid
erDiagram
    CATEGORIA ||--o{ PRODUTO : classifica
    CLIENTE ||--o{ ENDERECO : possui
    CLIENTE ||--o{ PEDIDO : realiza
    PEDIDO ||--o{ ITEM_PEDIDO : contem
    PRODUTO ||--o{ ITEM_PEDIDO : compoe
    PEDIDO ||--o| PAGAMENTO : recebe

    CATEGORIA {
        int id_categoria PK
        varchar nome UK
        varchar descricao
    }
    PRODUTO {
        int id_produto PK
        varchar nome
        decimal preco
        int estoque
        int id_categoria FK
    }
    CLIENTE {
        int id_cliente PK
        char cpf UK
        varchar nome
        varchar email UK
        varchar telefone
        date data_cadastro
    }
    ENDERECO {
        int id_endereco PK
        int id_cliente FK
        varchar rua
        varchar cidade
        char estado
        char cep
    }
    PEDIDO {
        int id_pedido PK
        int id_cliente FK
        datetime data_pedido
        enum status
        decimal valor_total
    }
    ITEM_PEDIDO {
        int id_pedido PK
        int id_produto PK
        int quantidade
        decimal preco_unitario
    }
    PAGAMENTO {
        int id_pagamento PK
        int id_pedido FK
        enum forma
        decimal valor
        enum status
        datetime data_pagamento
    }
~~~

### Regras de negócio e integridade

- Uma categoria pode classificar vários produtos; cada produto pertence a uma categoria.
- Um cliente pode possuir vários endereços e realizar vários pedidos.
- Os itens de um pedido são registrados em ITEM_PEDIDO; o mesmo produto aparece no máximo uma vez por pedido, com a quantidade consolidada. O conjunto de demonstração garante ao menos um item por pedido, regra conferida pelo script de validação.
- Cada pedido pode ter no máximo um pagamento registrado, garantido por uma restrição UNIQUE em pagamento.id_pedido.
- O faturamento recebido considera exclusivamente pagamentos com status aprovado.
- Pedidos cancelados são excluídos das consultas de vendas quando a regra da consulta assim determina.
- O preço registrado no item preserva o valor praticado no momento da compra, independentemente de alterações futuras no catálogo.

O banco aplica:

- Chaves primárias e estrangeiras com regras explícitas de atualização e exclusão.
- Restrições UNIQUE para CPF, e-mail, categoria e pagamento por pedido.
- Restrições CHECK para preços, valores, estoque, quantidades e formato numérico de CPF/CEP e sigla de UF. A validação do CPF verifica 11 dígitos, não o cálculo dos dígitos verificadores.
- Índices para chaves estrangeiras e colunas usadas em filtros e ordenações.
- Tipo DECIMAL para valores monetários, evitando imprecisão de ponto flutuante.

## Consultas analíticas

O arquivo 03_consultas.sql reúne 20 consultas organizadas por perguntas de negócio:

| Nº | Análise |
| ---: | --- |
| 1 | Catálogo de produtos e categorias |
| 2 | Produtos com estoque baixo |
| 3 | Pedidos com dados do cliente e status |
| 4 | Itens e subtotais de um pedido |
| 5 | Pedidos e compras aprovadas por cliente, incluindo quem nunca comprou |
| 6 | Produtos vendidos em pedidos não cancelados com pagamento aprovado |
| 7 | Valor dos itens por categoria, excluindo pedidos cancelados |
| 8 | Pagamentos PIX aprovados |
| 9 | Clientes sem pedidos |
| 10 | Faturamento recebido em novembro de 2025 |
| 11 | Produto de maior preço |
| 12 | Quantidade de produtos por categoria, incluindo categorias vazias |
| 13 | Valor médio dos pedidos não cancelados |
| 14 | Receita recebida por mês |
| 15 | Formas de pagamento por quantidade e valor aprovado |
| 16 | Pedidos sem pagamento aprovado |
| 17 | Valor financeiro do estoque por categoria |
| 18 | Clientes com mais de um pedido não cancelado |
| 19 | Ticket médio efetivamente recebido |
| 20 | Produtos sem venda com pagamento aprovado |

As consultas utilizam INNER JOIN, LEFT JOIN, NOT EXISTS, subconsultas, funções de agregação, GROUP BY, HAVING, CASE, funções de data e ordenação.

**Distinção importante:** a consulta 13 calcula a média dos pedidos não cancelados, inclusive pendentes. A consulta 19 calcula o ticket médio recebido, considerando apenas pagamentos aprovados.

## Indicadores do conjunto de demonstração

Os dados carregados permitem reproduzir estes resultados, que também são conferidos automaticamente pelo script de validação:

| Indicador | Resultado |
| --- | ---: |
| Pagamentos aprovados | 12 |
| Faturamento recebido | R$ 13.206,30 |
| Ticket médio recebido | R$ 1.100,53 |
| Produtos sem venda aprovada | 5 |

Esses valores descrevem somente o conjunto fictício incluído no repositório; não representam dados reais de uma operação comercial.

## Estrutura do repositório

~~~text
Loja-SQL/
├── .github/
│   └── workflows/
│       └── ci.yml
├── 00_reset_database.sql  # reset destrutivo para desenvolvimento/CI
├── 01_criar_tabelas.sql
├── 02_inserir_dados.sql
├── 03_consultas.sql
├── 04_validacoes.sql
├── 05_testes_restricoes.sql
└── README.md
~~~

| Arquivo | Responsabilidade |
| --- | --- |
| 00_reset_database.sql | Apaga e recria o banco; use somente em desenvolvimento/testes isolados |\n| 01_criar_tabelas.sql | Cria o banco se necessário e define tabelas, relacionamentos, restrições e índices sem apagar dados existentes |
| 02_inserir_dados.sql | Insere os registros fictícios de demonstração |
| 03_consultas.sql | Executa as 20 consultas analíticas |
| 04_validacoes.sql | Confere quantidades, consistência dos pedidos, pagamentos e indicadores esperados |
| 05_testes_restricoes.sql | Verifica se o MySQL rejeita operações que violam as restrições |

## Como executar

### Requisitos

- MySQL **8.0.16 ou superior**.
- MySQL Workbench ou cliente de linha de comando.
- A versão 8.0.16 é necessária porque versões anteriores do MySQL 8.0 não aplicavam efetivamente as restrições CHECK.

### Execução pelo terminal

Na pasta do projeto, execute os arquivos na ordem:

~~~bash
mysql -u root -p < 00_reset_database.sql\nmysql -u root -p < 01_criar_tabelas.sql
mysql -u root -p < 02_inserir_dados.sql
mysql -u root -p < 03_consultas.sql
mysql -u root -p < 04_validacoes.sql
mysql -u root -p < 05_testes_restricoes.sql
~~~

### Execução pelo MySQL Workbench

Abra uma conexão com o servidor MySQL e execute cada arquivo na ordem apresentada acima. Os scripts 03, 04 e 05 dependem da estrutura e dos dados criados pelos scripts anteriores.

> **Atenção:** `00_reset_database.sql` contém `DROP DATABASE IF EXISTS` e apaga integralmente o banco de demonstração. Execute-o somente em ambiente de estudo/teste e faça backup antes de utilizá-lo em qualquer ambiente com dados importantes. O script `01_criar_tabelas.sql` não remove o banco nem os dados existentes.

## Testes e integração contínua

O GitHub Actions executa o projeto automaticamente em serviços MySQL **8.0 e 8.4**. Em cada execução, o pipeline:

1. Inicializa um servidor MySQL limpo.
2. Aguarda a disponibilidade do serviço.
3. Cria o esquema e aplica as restrições.
4. Insere os dados de demonstração.
5. Executa as 20 consultas analíticas.
6. Confere a integridade dos registros e os indicadores esperados.
7. Executa testes negativos para confirmar que dados inválidos são rejeitados.

Os testes negativos cobrem valores monetários e estoque negativos, quantidade inválida, CPF e CEP fora do formato, duplicidade, chave estrangeira inexistente, pagamento duplicado e exclusão de cliente referenciado.

O workflow é acionado em push e pull_request. O status atualizado aparece no selo de CI no início deste README.

## Tecnologias e conceitos

- **SGBD:** MySQL 8
- **Linguagem:** SQL
- **Modelagem:** entidades, relacionamentos, cardinalidade e normalização
- **DDL/DML/DQL:** criação, carga, atualização e consulta de dados
- **Integridade:** PK, FK, UNIQUE, CHECK e restrições de exclusão
- **Consultas:** INNER JOIN, LEFT JOIN, subconsultas, NOT EXISTS, agregações e funções de data
- **Qualidade:** testes de consistência e testes negativos automatizados
- **Automação:** GitHub Actions

## Autor

**Luis Fillipe Backer Faria**  
Estudante de Bacharelado em Sistemas de Informação — UniLaSalle RJ

- [LinkedIn](https://www.linkedin.com/in/luis-fillipe-backer-faria-bb8101303/)
- [GitHub](https://github.com/lfillipebf-ai)

Projeto acadêmico de demonstração. Os dados são fictícios e os resultados podem ser reproduzidos executando os scripts no MySQL.
