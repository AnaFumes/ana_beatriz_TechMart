/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): Ana Beatriz Zancanaro Fumes
   TURMA: 2° ano do Ensino Medio | DATA: 09/12/2026
   ARQUIVO: 01_sprint1_ddl.sql
   ===================================================================== */

DROP DATABASE IF EXISTS db_techmart;

CREATE DATABASE IF NOT EXISTS db_techmart;
USE db_techmart;

CREATE TABLE regioes (
    id_regiao INT AUTO_INCREMENT PRIMARY KEY,
    nome_regiao VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE filiais (
    id_filial INT AUTO_INCREMENT PRIMARY KEY,
    nome_filial VARCHAR(150) NOT NULL UNIQUE,
    cidade VARCHAR(100) NOT NULL,
    id_regiao INT NOT NULL,
    FOREIGN KEY (id_regiao) REFERENCES regioes(id_regiao)
);

CREATE TABLE departamentos (
    id_departamento INT AUTO_INCREMENT PRIMARY KEY,
    nome_departamento VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE colaboradores (
    id_colaborador INT AUTO_INCREMENT PRIMARY KEY,
    nome_completo VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    cargo VARCHAR(100) NOT NULL,
    salario DECIMAL(10, 2) NOT NULL,
    id_filial INT NOT NULL,
    id_departamento INT, 
	FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
    FOREIGN KEY (id_departamento) REFERENCES departamentos(id_departamento),
    id_supervisor INT,
	FOREIGN KEY (id_supervisor) REFERENCES colaboradores(id_colaborador)
);

CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome_cliente VARCHAR(150) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE, 
    tipo_cliente VARCHAR(2) NOT NULL CHECK (tipo_cliente IN ('PF', 'PJ')),
    cidade VARCHAR(100) NOT NULL
);

CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome_categoria VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome_produto VARCHAR(150) NOT NULL UNIQUE,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    estoque INT DEFAULT 0,
    id_categoria INT NOT NULL,
    FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    data_pedido DATETIME NOT NULL,
    id_filial INT NOT NULL,
    id_colaborador INT NOT NULL,
    id_cliente INT, 
    valor_total DECIMAL (10,2) NOT NULL DEFAULT 0,
	FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
    FOREIGN KEY (id_colaborador) REFERENCES colaboradores(id_colaborador),
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

CREATE TABLE itens_pedido (
    id_pedido INT,
    id_produto INT,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL,
	FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
    FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
);

CREATE TABLE log_auditoria_operacoes (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_operacao VARCHAR(50) NOT NULL,
    descricao VARCHAR (300) NOT NULL,
    usuario_banco VARCHAR(100) NOT NULL
);


