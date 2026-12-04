# 🛒 TechMart - Banco de Dados

Projeto de modelagem, implementação e manipulação de banco de dados relacional desenvolvido para a disciplina de **Banco de Dados (BCD)**. O sistema simula a estrutura de dados de uma loja de tecnologia (*TechMart*), contemplando o gerenciamento de produtos, clientes, pedidos e controle de estoque.

---

## 📋 Sobre o Projeto

O objetivo deste trabalho é aplicar na prática os conceitos de bancos de dados relacionais, desde a criação das estruturas (DDL) e inserção de registros (DML), até a realização de consultas (DQL) e geração de backups de segurança.

---

## 🗂️ Estrutura do Repositório

Com base nos arquivos do projeto, o repositório está organizado da seguinte forma:

* `01_criacao_tabelas.sql` *(ou nome correspondente)* — Scripts DDL (`CREATE TABLE`, chaves primárias e estrangeiras).
* `02_insercao_dados.sql` — Scripts DML (`INSERT`) para povoamento inicial do banco.
* `03_consultas.sql` — Scripts DQL (`SELECT`, `JOIN`, filtros e agregações).
* `04_backup_db_techmart_full.sql` — Dump completo contendo toda a estrutura e os dados do banco `db_techmart`.

*(Ajuste os nomes dos arquivos acima caso sejam diferentes no seu diretório).*

---

## 🛠️ Tecnologias Utilizadas

* **SGBD:** MySQL / MariaDB *(ou PostgreSQL / SQL Server, altere conforme o que você usou)*
* **Ferramenta de Gestão:** MySQL Workbench / DBeaver / VS Code
* **Versionamento:** Git & GitHub

---

## 🚀 Como Executar o Projeto

Para restaurar o banco de dados na sua máquina local utilizando o arquivo de backup completo:

1. Clone este repositório:
   ```bash
   git clone https://github.com
   ```
2. Abra o seu SGBD (ex: MySQL Workbench) ou terminal SQL.
3. Crie um novo banco de dados (caso o script de backup não crie automaticamente):
   ```sql
   CREATE DATABASE db_techmart;
   USE db_techmart;
   ```
4. Importe ou execute o arquivo **`04_backup_db_techmart_full.sql`**.

---

## ✒️ Autoria

* **Ana Beatriz Z. Fumes** — *Desenvolvimento e Modelagem* — Turma **1DEV**
