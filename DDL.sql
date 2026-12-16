-- 1. CRIAÇÃO DAS TABELAS

CREATE TABLE rota (
    id_rota SERIAL PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE cidade (
    id_cidade SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cep VARCHAR(10),
    id_rota INT NOT NULL REFERENCES rota(id_rota) ON DELETE RESTRICT
);

CREATE TABLE cliente (
    id_cliente SERIAL PRIMARY KEY,
    razao_social VARCHAR(150) NOT NULL,
    cnpj VARCHAR(18) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    email VARCHAR(100),
    endereco VARCHAR(200) NOT NULL,
    id_cidade INT NOT NULL REFERENCES cidade(id_cidade) ON DELETE RESTRICT
);

CREATE TABLE motorista (
    id_motorista SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cnh VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE veiculo (
    id_veiculo SERIAL PRIMARY KEY,
    placa VARCHAR(10) NOT NULL UNIQUE,
    modelo VARCHAR(50) NOT NULL,
    capacidade_carga_kg NUMERIC(10,2) NOT NULL CHECK (capacidade_carga_kg > 0)
);

CREATE TABLE produto (
    id_produto SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    peso_kg NUMERIC(10,3) NOT NULL CHECK (peso_kg > 0),
    preco_unitario NUMERIC(10,2) NOT NULL CHECK (preco_unitario >= 0),
    qtd_estoque INT NOT NULL DEFAULT 0 CHECK (qtd_estoque >= 0),
    qtd_avaria INT NOT NULL DEFAULT 0 CHECK (qtd_avaria >= 0)
);

CREATE TABLE pedido (
    id_pedido SERIAL PRIMARY KEY,
    data_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'PENDENTE'
        CHECK (status IN ('PENDENTE', 'EM_TRANSPORTE', 'ENTREGUE', 'PARCIALMENTE_ENTREGUE', 'CANCELADO')),
    id_cliente INT NOT NULL REFERENCES cliente(id_cliente) ON DELETE RESTRICT
);

CREATE TABLE item_pedido (
    id_item_pedido SERIAL PRIMARY KEY,
    id_pedido INT NOT NULL REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    id_produto INT NOT NULL REFERENCES produto(id_produto) ON DELETE RESTRICT,
    quantidade INT NOT NULL CHECK (quantidade > 0)
);

CREATE TABLE romaneio (
    id_romaneio SERIAL PRIMARY KEY,
    data_saida TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'EM_MONTAGEM'
        CHECK (status IN ('EM_MONTAGEM', 'EM_TRANSITO', 'CONCLUIDO')),
    peso_total_kg NUMERIC(10,3) NOT NULL DEFAULT 0.000 CHECK (peso_total_kg >= 0),
    id_rota INT NOT NULL REFERENCES rota(id_rota) ON DELETE RESTRICT,
    id_veiculo INT NOT NULL REFERENCES veiculo(id_veiculo) ON DELETE RESTRICT,
    id_motorista INT NOT NULL REFERENCES motorista(id_motorista) ON DELETE RESTRICT
);

CREATE TABLE item_romaneio (
    id_item_romaneio SERIAL PRIMARY KEY,
    id_romaneio INT NOT NULL REFERENCES romaneio(id_romaneio) ON DELETE CASCADE,
    id_item_pedido INT NOT NULL REFERENCES item_pedido(id_item_pedido) ON DELETE RESTRICT,
    qtd_separada INT NOT NULL CHECK (qtd_separada > 0),
    qtd_entregue INT DEFAULT 0 CHECK (qtd_entregue >= 0),
    qtd_avaria INT DEFAULT 0 CHECK (qtd_avaria >= 0)
);

-- 2. TRIGGERS E FUNÇÕES

-- Function/Trigger 1: Validação de Rota e Excesso de Peso
CREATE OR REPLACE FUNCTION fn_validar_item_romaneio()
RETURNS TRIGGER AS $$
DECLARE
    v_cap_veiculo NUMERIC(10,3);
    v_peso_item NUMERIC(10,3);
    v_peso_atual_romaneio NUMERIC(10,3);
    v_peso_novo_total NUMERIC(10,3);
    v_rota_romaneio INT;
    v_rota_pedido INT;
    v_nome_rota_romaneio VARCHAR(50);
    v_nome_rota_pedido VARCHAR(50);
BEGIN
    SELECT r.id_rota, r.nome
      INTO v_rota_romaneio, v_nome_rota_romaneio
      FROM romaneio rom
      JOIN rota r ON rom.id_rota = r.id_rota
     WHERE rom.id_romaneio = NEW.id_romaneio;

    SELECT r.id_rota, r.nome
      INTO v_rota_pedido, v_nome_rota_pedido
      FROM item_pedido ip
      JOIN pedido p ON ip.id_pedido = p.id_pedido
      JOIN cliente c ON p.id_cliente = c.id_cliente
      JOIN cidade cid ON c.id_cidade = cid.id_cidade
      JOIN rota r ON cid.id_rota = r.id_rota
     WHERE ip.id_item_pedido = NEW.id_item_pedido;

    -- RN02: Validação de rota ocorre antes do cálculo de carga para evitar alocar pedidos de outra região
    IF v_rota_romaneio <> v_rota_pedido THEN
        RAISE EXCEPTION 'BLOQUEIO DE ROTA: O pedido pertence à % (Rota %), mas o Romaneio % está configurado para a % (Rota %)!',
            v_nome_rota_pedido, v_rota_pedido, NEW.id_romaneio, v_nome_rota_romaneio, v_rota_romaneio;
    END IF;

    SELECT v.capacidade_carga_kg::NUMERIC(10,3)
      INTO v_cap_veiculo
      FROM romaneio rom
      JOIN veiculo v ON rom.id_veiculo = v.id_veiculo
     WHERE rom.id_romaneio = NEW.id_romaneio;

    SELECT peso_kg
      INTO v_peso_item
      FROM item_pedido ip
      JOIN produto prod ON ip.id_produto = prod.id_produto
     WHERE ip.id_item_pedido = NEW.id_item_pedido;

    SELECT COALESCE(SUM(ir.qtd_separada * p.peso_kg), 0)
      INTO v_peso_atual_romaneio
      FROM item_romaneio ir
      JOIN item_pedido ip ON ir.id_item_pedido = ip.id_item_pedido
      JOIN produto p ON ip.id_produto = p.id_produto
     WHERE ir.id_romaneio = NEW.id_romaneio
       AND ir.id_item_romaneio <> COALESCE(NEW.id_item_romaneio, -1);

    v_peso_novo_total := v_peso_atual_romaneio + (NEW.qtd_separada * v_peso_item);

    -- RN01: Bloqueio por excesso de peso em relação à capacidade máxima do veículo
    IF v_peso_novo_total > v_cap_veiculo THEN
        RAISE EXCEPTION 'EXCESSO DE PESO: Operação cancelada! Capacidade do veículo: % kg. Peso atual: % kg. Tentativa de carga: % kg (Total final seria % kg).',
            v_cap_veiculo, v_peso_atual_romaneio, (NEW.qtd_separada * v_peso_item), v_peso_novo_total;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_item_romaneio
BEFORE INSERT OR UPDATE ON item_romaneio
FOR EACH ROW EXECUTE FUNCTION fn_validar_item_romaneio();


-- Function/Trigger 2: Atualização Automática de Peso
CREATE OR REPLACE FUNCTION fn_atualizar_peso_romaneio()
RETURNS TRIGGER AS $$
DECLARE
    v_id_romaneio INT;
BEGIN
    v_id_romaneio := COALESCE(NEW.id_romaneio, OLD.id_romaneio);

    UPDATE romaneio
       SET peso_total_kg = (
           SELECT COALESCE(SUM(ir.qtd_separada * prod.peso_kg), 0)
             FROM item_romaneio ir
             JOIN item_pedido ip ON ir.id_item_pedido = ip.id_item_pedido
             JOIN produto prod ON ip.id_produto = prod.id_produto
            WHERE ir.id_romaneio = v_id_romaneio
       )
     WHERE id_romaneio = v_id_romaneio;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_atualizar_peso_romaneio
AFTER INSERT OR UPDATE OR DELETE ON item_romaneio
FOR EACH ROW EXECUTE FUNCTION fn_atualizar_peso_romaneio();


-- Procedure: Baixa Parcial e Avarias
CREATE OR REPLACE PROCEDURE sp_registrar_baixa_item_romaneio(
    p_id_item_romaneio INT,
    p_qtd_entregue INT,
    p_qtd_avaria INT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_qtd_separada INT;
    v_id_produto INT;
    v_id_pedido INT;
    v_status_pedido VARCHAR(30);
BEGIN
    SELECT ir.qtd_separada, ip.id_produto, ip.id_pedido
      INTO v_qtd_separada, v_id_produto, v_id_pedido
      FROM item_romaneio ir
      JOIN item_pedido ip ON ir.id_item_pedido = ip.id_item_pedido
     WHERE ir.id_item_romaneio = p_id_item_romaneio;

    IF (p_qtd_entregue + p_qtd_avaria) <> v_qtd_separada THEN
        RAISE EXCEPTION 'DIVERGÊNCIA NA BAIXA: A quantidade separada foi de % un. A soma da entrega (%) e avaria (%) é diferente!',
            v_qtd_separada, p_qtd_entregue, p_qtd_avaria;
    END IF;

    UPDATE item_romaneio
       SET qtd_entregue = p_qtd_entregue,
           qtd_avaria = p_qtd_avaria
     WHERE id_item_romaneio = p_id_item_romaneio;

    UPDATE produto
       SET qtd_estoque = qtd_estoque - p_qtd_entregue - p_qtd_avaria,
           qtd_avaria = qtd_avaria + p_qtd_avaria
     WHERE id_produto = v_id_produto;

    IF p_qtd_avaria > 0 THEN
        v_status_pedido := 'PARCIALMENTE_ENTREGUE';
    ELSE
        v_status_pedido := 'ENTREGUE';
    END IF;

    UPDATE pedido
       SET status = v_status_pedido
     WHERE id_pedido = v_id_pedido;
END;
$$;
