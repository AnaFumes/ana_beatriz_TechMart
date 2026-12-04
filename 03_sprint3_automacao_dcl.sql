-- =================================================================== --
  -- HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
 --  CANDIDATO(A): Ana Beatriz Zancanaro Fumes
  -- TURMA: 2° ano do Ensino Medio | DATA: 09/12/2026
  -- ARQUIVO: 03_sprint3_automacao_dcl.sql
  -- ===================================================================== ----
   
   USE db_techmart;

-- =======================================================================
-- 3.1 Campanha Promocional Automatizada 
-- =======================================================================

-- 1. Campanha Promocional Automatizada --------------------------------------------------

DELIMITER //

CREATE PROCEDURE sp_aplicar_desconto_categoria (
    IN p_id_categoria INT,
    IN p_percentual DECIMAL(5,2)
)
BEGIN
    DECLARE v_qtd_afetada INT;

    IF p_percentual <= 0 OR p_percentual > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: O desconto deve ser maior que 0% e no máximo 50%.';
    ELSE
        UPDATE produtos
        SET preco = preco - (preco * (p_percentual / 100))
        WHERE id_categoria = p_id_categoria;

        SET v_qtd_afetada = ROW_COUNT();

        INSERT INTO log_auditoria_operacoes (descricao, quantidade_afetada, data_operacao)
        VALUES ('Desconto aplicado na categoria', v_qtd_afetada, NOW());
    END IF;
END //

DELIMITER ;

-- 2. Classificador Automático de Clientes -----------------------------------------------

DELIMITER //

CREATE FUNCTION fn_classificar_fidelidade_cliente (
    p_id_cliente INT
)
RETURNS VARCHAR(30)
DETERMINISTIC
BEGIN
    DECLARE v_total_gasto DECIMAL(10,2);
    DECLARE v_selo VARCHAR(30);

    SELECT IFNULL(SUM(valor_total), 0)
    INTO v_total_gasto
    FROM pedidos
    WHERE id_cliente = p_id_cliente; -- Ajustado para o padrão id_cliente

    IF v_total_gasto > 10000.00 THEN
        SET v_selo = 'DIAMANTE';
    ELSEIF v_total_gasto >= 2000.00 THEN
        SET v_selo = 'OURO';
    ELSEIF v_total_gasto >= 1.00 THEN
        SET v_selo = 'PRATA';
    ELSE
        SET v_selo = 'PROSPECT (SEM COMPRAS)';
    END IF;

    RETURN v_selo;
END //

DELIMITER ;

-- ================================================================
-- 3.2 Blindagem Reativa de Estoque e Faturamento
-- ================================================================

-- 1. Barreira Contra Furo de Estoque (Antes de registrar o item vendido) --------------------------

DELIMITER //

CREATE TRIGGER trg_antes_inserir_item
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_oficial DECIMAL(10,2);

    SELECT estoque, preco 
    INTO v_estoque_atual, v_preco_oficial
    FROM produtos 
    WHERE id_produto = NEW.id_produto; -- Ajustado para o padrão id_produto

    IF NEW.quantidade > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: Estoque insuficiente para a quantidade solicitada.';
    END IF;

    -- Ajustado de preco_praticado para preco_unitario (confira o nome na sua tabela)
    IF NEW.preco_unitario IS NULL OR NEW.preco_unitario <= 0 THEN
        SET NEW.preco_unitario = v_preco_oficial;
    END IF;
END //

DELIMITER ;

-- 2. Baixa de Prateleira e Atualização da Conta (Logo após registrar o item vendido) ----------------

DELIMITER //

CREATE TRIGGER trg_apos_inserir_item
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    UPDATE pedidos
    SET valor_total = valor_total + (NEW.quantidade * NEW.preco_unitario)
    WHERE id_pedido = NEW.id_pedido;

    -- Corrigido: estava NEW.produto_id, agora está NEW.id_produto
    INSERT INTO log_auditoria_operacoes (descricao, quantidade_afetada, data_operacao)
    VALUES (CONCAT('Baixa de estoque - Produto ID: ', NEW.id_produto), NEW.quantidade, NOW());
END //

DELIMITER ;

-- 3. Devolução de Mercadoria (Quando um item é removido do pedido) ---------------------------

DELIMITER //

CREATE TRIGGER trg_apos_deletar_item
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

    UPDATE pedidos
    SET valor_total = valor_total - (OLD.quantidade * OLD.preco_unitario)
    WHERE id_pedido = OLD.id_pedido;

    INSERT INTO log_auditoria_operacoes (descricao, quantidade_afetada, data_operacao)
    VALUES (CONCAT('Estorno de estoque - Produto ID: ', OLD.id_produto), OLD.quantidade, NOW());
END //

DELIMITER ;

-- ==============================================================================
-- 3.3 Perfis de Acesso e Segurança da Informação
-- ==============================================================================

CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT INSERT, UPDATE, DELETE ON db_techmart.produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';
GRANT SELECT ON db_techmart.produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedido TO 'operador_pdv'@'localhost';

FLUSH PRIVILEGES;

-- 4. AJUSTE DE AUDITORIA (Remove alteração direta em produtos do gerente)
REVOKE INSERT, UPDATE, DELETE ON db_techmart.produtos FROM 'gerente_comercial'@'localhost';
FLUSH PRIVILEGES;





