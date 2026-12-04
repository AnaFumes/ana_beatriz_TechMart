/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): Ana Beatriz Zancanaro Fumes
   TURMA: 2° ano do Ensino Medio | DATA: 09/12/2026
   ARQUIVO: 02_sprint2_dml_dql.sql
   ===================================================================== */

USE db_techmart;

INSERT INTO regioes (id_regiao, nome_regiao) VALUES
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

INSERT INTO filiais (id_filial, nome_filial, cidade, id_regiao) VALUES
(10, 'TechMart SP Paulo', 'Sao Paulo',1),
(20, 'TechMart RJ Copacabana','Rio de Janeiro', 1),
(30, 'TechMart PR Curitiba', 'Curitiba', 2),
(40, 'TechMart PE Recife', 'Recife', 3);

INSERT INTO departamentos (id_departamento, nome_departamento) VALUES
(1, 'TI & Inovacao'),
(2, 'Comercial & Vendas'),
(3, 'Recursos Humanos'),
(4, 'Logistica & Suprimentos');

INSERT INTO colaboradores (id_colaborador, nome_completo, email, cargo, salario, id_filial, id_departamento, id_supervisor) VALUES
(1, 'Fernando Silva', 'fernando@techmart.com','diretor Geral', 12000.00, 10, 2, NULL),
(2, 'Roberto Costa','roberto@techmart.com', 'Lider de TI', 8500.00, 10, 1, 1),
(3, 'Mariana Souza', 'mariana@techmart.com','Analise de Sistemas', 5800.00, 10, 1, 2),
(4, 'Lucas Oliveira','lucas@techmart.com','Executivo de Vendas', 4200.00, 10, 2, 1),
(5, 'Camila Rocha','camilla@techmart.com', 'Gerente Regional', 9000.00, 20, 2, 1),
(6, 'Gabriel Santos','gabriel@techmart.com','Vendedor Pleno', 3400.00, 20, 2, 5),
(7, 'Patricia Melo','patricia@techmart.com','Analista de RH', 4600.00, 30, 3, 5),
(8, 'Diego Ferreira','diego@techmart.com','Trainee Corporativo', 2100.00, 40, NULL, 3);

INSERT INTO clientes (id_cliente, nome_cliente, documento, tipo_cliente, cidade) VALUES
(101, 'Alpha Tech Solutions SA', '11.222.333/0001-01' ,'PJ', 'Sao Paulo'),
(102, 'Ana Beatriz Nogueira ','123.456.789-00', 'PF', 'Sao Paulo'),
(103, 'Carlos Eduardo Lopes', '234.567.890-11', 'PF', 'Rio de Janeiro'),
(104, 'SulVarejo Comércio LTDA', '44.555.666/0001-99', 'PJ', 'Curitiba'),
(105, 'Fernanda Vasconcelos', '345.678.901-22', 'PF', 'Belo Horizonte'),
(106, 'Nordeste Digital ME', '77.888.999/0001-55', 'PJ', 'Recife');

INSERT INTO categorias (id_categoria, nome_categoria) VALUES
(1, 'Hardware & Notebooks'),
(2, 'Periféricos & Acessórios'),
(3, 'Redes & Servidores'),
(4, 'Mobiliário Corporativo');

INSERT INTO produtos (id_produto, nome_produto, preco_unitario, estoque, id_categoria) VALUES
(1001, 'Notebook Pro Workstation', 6000.00, 20, 1),
(1002, 'SSD NVMe 1TB Ultra', 500, 40, 1),
(1003, 'Mouse Vertical Ergonômico', 400, 60, 2),
(1004, 'Teclado Mecânico RGB ', 400, 35, 2),
(1005, 'Switch Gigabit 24 Portas', 1500.00, 12, 3),
(1006, 'Roteador Wi-Fi 6 Mesh', 800, 25, 3);

INSERT INTO pedidos (id_pedido, data_pedido, id_filial, id_colaborador, id_cliente, valor_total) VALUES
(5001, '2026-10-01', 10, 4, 101, 13000.00),
(5002, '2026-10-03', 10, 4, 102, 600),
(5003, '2026-10-05', 20, 6, 103, 3000),
(5004, '2026-10-10', 30, 7, 104, 1600.00),
(5005, '2026-10-12', 10, 4, 101, 1500.00),
(5006, '2026-10-15', 20, 6, NULL, 400);

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario ) VALUES
(5001, 1001, 2, 6.000),
(5001, 1002, 2, 500.00),
(5002, 1003, 1, 200.00),
(5002, 1004, 1, 400.00),
(5003, 1005, 2, 1500.00),
(5004, 1006, 2, 800.00),
(5005, 1002, 3, 500.00),
(5006, 1003, 2, 200.00);

-- Todo essa seção foi feita com ajuda da IA
SELECT 
    f.nome_filial, -- f. (forma reduzida de dizer que é a tabela filial)
    COUNT(p.id_pedido) AS total_pedidos, -- count serve para contar a quantidade de consultas do id-pedido
    COALESCE(SUM(p.valor_total), 0) AS faturamento_total, -- COALESCE serve para retoma o primeiro valor
    COALESCE(AVG(p.valor_total), 0) AS ticket_medio
FROM filiais f
LEFT JOIN pedidos p ON f.id_filial = p.id_filial -- retorna todos os registros da tabela da esquerda e os registros correspondentes da tabela da direita
GROUP BY f.id_filial, f.nome_filial -- GROUP BY agrupa os dados da coluna correspondente 
ORDER BY faturamento_total DESC;


SELECT 
    c.nome_categoria,
    COUNT(p.id_produto) AS qtd_produtos_distintos,
    SUM(p.preco_unitario * p.estoque) AS valor_total_estoque
FROM categorias c
INNER JOIN produtos p ON c.id_categoria = p.id_categoria
GROUP BY c.id_categoria, c.nome_categoria
HAVING valor_total_estoque > 25000.00; -- serve para filtrar os resultados de uma consulta após a aplicação de um agrupamento


SELECT 
    p.id_pedido,
    p.data_pedido,
    cli.nome_cliente,
    cli.tipo_cliente,
    f.nome_filial,
    col.nome_completo AS nome_vendedor,
    p.valor_total
FROM pedidos p
INNER JOIN clientes cli ON p.id_cliente = cli.id_cliente
INNER JOIN filiais f ON p.id_filial = f.id_filial
INNER JOIN colaboradores col ON p.id_colaborador = col.id_colaborador;


SELECT 
    d.nome_departamento,
    COUNT(c.id_colaborador) AS total_funcionarios,
    COALESCE(SUM(c.salario), 0) AS custo_total_folha
FROM departamentos d
LEFT JOIN colaboradores c ON d.id_departamento = c.id_departamento
GROUP BY d.id_departamento, d.nome_departamento;


SELECT 
    c.nome_categoria,
    p.nome_produto,
    p.preco_unitario
FROM produtos p
RIGHT JOIN categorias c ON p.id_categoria = c.id_categoria;


SELECT 
    col.nome_completo AS colaborador,
    col.cargo,
    col.salario,
    COALESCE(sup.nome_completo, 'Sem Supervisor (Diretoria)') AS supervisor,
    COALESCE(sup.cargo, '-') AS cargo_supervisor
FROM colaboradores col
LEFT JOIN colaboradores sup ON col.id_supervisor = sup.id_colaborador;


SELECT 
    c.nome_completo AS colaborador,
    c.cargo,
    c.salario,
    f.nome_filial
FROM colaboradores c
INNER JOIN filiais f ON c.id_filial = f.id_filial
WHERE c.salario > (
    SELECT AVG(salario) 
    FROM colaboradores
);

SELECT 
    c.id_cliente,
    c.nome_cliente,
    c.cidade
FROM clientes c
WHERE EXISTS (
    SELECT 1 
    FROM pedidos p 
    WHERE p.id_cliente = c.id_cliente
);

SELECT 
    c.id_cliente,
    c.nome_cliente,
    c.cidade
FROM clientes c
WHERE NOT EXISTS (
    SELECT 1 
    FROM pedidos p 
    WHERE p.id_cliente = c.id_cliente
);

SELECT 
nome_cliente AS entidade_nome,
cidade,
'Cliente' AS tipo_entidade
FROM clientes

UNION ALL

SELECT 
nome_filial AS entidade_nome,
cidade,
'Filial' AS tipo_entidade
FROM filiais;

WITH VendasPorColaborador AS (
    SELECT 
        c.id_colaborador,
        c.nome_completo AS nome_vendedor,
        COALESCE(SUM(p.valor_total), 0) AS total_vendido
    FROM colaboradores c
    INNER JOIN pedidos p ON c.id_colaborador = p.id_colaborador
    GROUP BY c.id_colaborador, c.nome_completo
)

SELECT 
    id_colaborador,
    nome_vendedor,
    total_vendido
FROM VendasPorColaborador
WHERE total_vendido > (
    SELECT AVG(total_vendido) 
    FROM VendasPorColaborador
);



