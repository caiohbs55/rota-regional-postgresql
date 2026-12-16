-- 1. VISÃO DE PEDIDOS PENDENTES AGRUPADOS POR ROTA

CREATE OR REPLACE VIEW vw_pedidos_pendentes_por_rota AS
SELECT
    r.nome AS rota,
    cid.nome AS cidade,
    cli.razao_social AS cliente,
    p.id_pedido,
    p.data_pedido,
    p.status AS status_pedido,
    SUM(ip.quantidade * prod.peso_kg) AS peso_total_pedido_kg,
    SUM(ip.quantidade * prod.preco_unitario) AS valor_total_pedido
FROM pedido p
JOIN cliente cli ON p.id_cliente = cli.id_cliente
JOIN cidade cid ON cli.id_cidade = cid.id_cidade
JOIN rota r ON cid.id_rota = r.id_rota
JOIN item_pedido ip ON p.id_pedido = ip.id_pedido
JOIN produto prod ON ip.id_produto = prod.id_produto
WHERE p.status = 'PENDENTE'
GROUP BY r.nome, cid.nome, cli.razao_social, p.id_pedido, p.data_pedido, p.status
ORDER BY r.nome, cid.nome, p.data_pedido;


-- 2. CONSULTAS DE RELATÓRIO E ACOMPANHAMENTO

-- Relatório A: Consultar todos os pedidos pendentes agrupados por rota
SELECT * FROM vw_pedidos_pendentes_por_rota;

-- Relatório B: Posição do Estoque Geral (Estoque Disponível vs. Avariado)
SELECT
    id_produto,
    nome,
    peso_kg,
    qtd_estoque AS estoque_disponivel,
    qtd_avaria AS estoque_danificado
FROM produto
ORDER BY id_produto;

-- Relatório C: Resumo dos Romaneios e Capacidade Usada dos Veículos
SELECT
    rom.id_romaneio,
    r.nome AS rota,
    v.modelo AS veiculo,
    v.capacidade_carga_kg AS capacidade_maxima,
    rom.peso_total_kg AS peso_carregado,
    (v.capacidade_carga_kg - rom.peso_total_kg) AS capacidade_disponivel_kg,
    rom.status AS status_viagem
FROM romaneio rom
JOIN rota r ON rom.id_rota = r.id_rota
JOIN veiculo v ON rom.id_veiculo = v.id_veiculo
ORDER BY rom.id_romaneio;


-- 3. DEMONSTRAÇÃO PRÁTICA DAS REGRAS (EXECUTAR LINHA A LINHA)
-- Nota: Execute em uma base recém-populada pelo script DML para que os IDs fixos
-- (romaneio 2 e 3, item_romaneio 3, item_pedido 1, 2, 5, 6, pedido 5) correspondam exatamente.

-- DEMO 1: Baixa Parcial e Gestão de Avarias no Romaneio 2 (item_romaneio ID 3 -> item_pedido ID 6, Pedido 5)
-- Cenário: 50 engradados separados; 48 entregues e 2 avariados no trajeto.
BEGIN;
CALL sp_registrar_baixa_item_romaneio(
    p_id_item_romaneio := 3,
    p_qtd_entregue := 48,
    p_qtd_avaria := 2
);

-- Conferir o resultado da baixa:
-- a) Status do Pedido 5 alterado para 'PARCIALMENTE_ENTREGUE'
SELECT id_pedido, status FROM pedido WHERE id_pedido = 5;

-- b) Estoque disponível reduzido em 50 e estoque de avarias incrementado em 2 no produto 5
SELECT id_produto, nome, qtd_estoque, qtd_avaria FROM produto WHERE id_produto = 5;
COMMIT;


-- DEMO 2: Teste de Bloqueio por Excesso de Peso (RN01)
-- Cria Romaneio 3 na Rota Norte com Caminhonete HR (capacidade: 1500.00 kg)
INSERT INTO romaneio (id_rota, id_veiculo, id_motorista, status)
VALUES (1, 1, 1, 'EM_MONTAGEM'); -- Cria o Romaneio ID 3

-- Inserir Item 1 do Pedido 1 (30 x 30 kg = 900 kg) -> Sucesso
INSERT INTO item_romaneio (id_romaneio, id_item_pedido, qtd_separada)
VALUES (3, 1, 30);

-- Inserir Item 2 do Pedido 1 (20 x 18 kg = 360 kg) -> Sucesso (Carga acumulada: 1.260 kg)
INSERT INTO item_romaneio (id_romaneio, id_item_pedido, qtd_separada)
VALUES (3, 2, 20);

-- Tentativa de inserir Item 5 do Pedido 4 (40 x 12.5 kg = 500 kg -> total 1.760 kg > 1.500 kg)
-- Deve falhar com EXCESSO DE PESO e não alterar o peso_total_kg (permanece 1.260 kg):
BEGIN;
INSERT INTO item_romaneio (id_romaneio, id_item_pedido, qtd_separada)
VALUES (3, 5, 40);
ROLLBACK;

SELECT id_romaneio, peso_total_kg FROM romaneio WHERE id_romaneio = 3;


-- DEMO 3: Teste de Bloqueio por Cruzamento de Rota (RN02)
-- Tentativa de inserir o Item 6 (Pedido 5, Rota Local) no Romaneio 3 (Rota Norte).
-- Deve falhar com BLOQUEIO DE ROTA:
BEGIN;
INSERT INTO item_romaneio (id_romaneio, id_item_pedido, qtd_separada)
VALUES (3, 6, 50);
ROLLBACK;
