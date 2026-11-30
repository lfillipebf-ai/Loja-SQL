# Loja SQL — Banco de Dados de E-commerce

Projeto de modelagem e análise de dados de uma loja virtual, desenvolvido em **MySQL 8.0.16+**. Demonstra criação de esquema relacional, integridade referencial, carga de dados fictícios, consultas analíticas e validações automatizadas.

## Objetivo

Representar operações comuns de e-commerce e responder perguntas de negócio sobre catálogo, estoque, clientes, pedidos e pagamentos.

> Todos os registros inseridos pelos scripts são fictícios e servem exclusivamente para demonstração.

## Modelo relacional

O banco possui sete tabelas:

| Tabela | Responsabilidade |
| --- | --- |
| `categoria` | Classificação dos produtos |
| `produto` | Catálogo, preço, estoque e categoria |
| `cliente` | Dados cadastrais e identificadores únicos |
| `endereco` | Endereços associados aos clientes |
| `pedido` | Compras, datas, situação e valor total |
| `item_pedido` | Produtos, quantidades e preços registrados em cada pedido |
| `pagamento` | Forma, valor, data e situação do pagamento |

Relacionamentos: uma categoria possui vários produtos; um cliente pode ter vários endereços e pedidos; um pedido possui vários itens; cada item referencia um produto; cada pedido possui no máximo um registro de pagamento neste modelo.

## Regras de integridade

- Chaves primárias e estrangeiras.
- CPF, e-mail e nome da categoria únicos.
- Restrições `CHECK` contra preços, valores e estoques negativos e quantidades não positivas.
- Exclusão restrita quando existem registros dependentes.
- Índices em chaves estrangeiras e campos usados em filtros frequentes.
- Valores monetários armazenados com `DECIMAL`.

## Consultas e análise

O arquivo `03_consultas.sql` contém 18 consultas com:

- JOIN entre produtos, categorias, clientes, pedidos e pagamentos.
- LEFT JOIN para identificar clientes sem pedidos e categorias sem produtos.
- Agregações com `SUM`, `COUNT`, `AVG` e `ROUND`.
- `GROUP BY` e `HAVING` para análises por cliente, categoria e forma de pagamento.
- Faturamento mensal e total de compras considerando somente pagamentos aprovados.
- Produtos vendidos com pagamento aprovado, estoque baixo e valor financeiro em estoque.
- Identificação de pedidos sem pagamento aprovado.

**Regra de negócio:** faturamento recebido considera somente pagamentos com status `aprovado`. Análises de itens excluem pedidos cancelados quando indicado na consulta.

## Estrutura do repositório

```text
Loja-SQL/
├── .github/
│   └── workflows/
│       └── ci.yml
├── 01_criar_tabelas.sql
├── 02_inserir_dados.sql
├── 03_consultas.sql
├── 04_validacoes.sql
└── README.md
```

## Como executar

Requisito: MySQL **8.0.16 ou superior**, necessário para aplicação efetiva de restrições `CHECK`.

Execute os arquivos na ordem abaixo no MySQL Workbench ou no cliente de linha de comando:

```bash
mysql -u root -p < 01_criar_tabelas.sql
mysql -u root -p < 02_inserir_dados.sql
mysql -u root -p < 03_consultas.sql
mysql -u root -p < 04_validacoes.sql
```

Ou, depois de abrir o cliente MySQL:

```sql
source 01_criar_tabelas.sql;
source 02_inserir_dados.sql;
source 03_consultas.sql;
source 04_validacoes.sql;
```

> **Atenção:** `01_criar_tabelas.sql` executa `DROP DATABASE IF EXISTS loja_ecommerce` antes de recriar o banco. Isso apaga os dados existentes desse banco. Use somente em ambiente de estudo/teste e faça backup antes de executar em qualquer ambiente com dados importantes.

## Testes automatizados

O GitHub Actions inicia um serviço MySQL 8 limpo e executa criação do esquema, carga de dados, todas as consultas e testes de consistência entre os totais dos pedidos, itens e pagamentos. O workflow roda em pushes e pull requests.

## Tecnologias e conceitos

MySQL 8 · SQL DDL/DML/DQL · Modelagem relacional · PK/FK/UNIQUE/CHECK · Índices · INNER JOIN/LEFT JOIN · Subconsultas · Agregações · GROUP BY/HAVING/ORDER BY · Integridade de dados · GitHub Actions.

## Autor

**Luis Fillipe Backer Faria**  
Estudante de Bacharelado em Sistemas de Informação — UniLaSalle RJ

- [LinkedIn](https://www.linkedin.com/in/luis-fillipe-backer-faria-bb8101303/)
- [GitHub](https://github.com/lfillipebf-ai)

Projeto acadêmico de demonstração. Os dados são fictícios; os resultados dependem da execução dos scripts no MySQL.
