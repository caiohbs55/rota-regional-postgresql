-- 1. ZONAS DE ENTREGA (ROTAS)

INSERT INTO rota (nome) VALUES
('Rota Norte'),  -- ID 1: Castro, Jaguariaíva, Carambeí, Arapoti
('Rota Local'),  -- ID 2: Ponta Grossa
('Rota Leste'),  -- ID 3: Palmeira, Irati, Guarapuava
('Rota Sul');    -- ID 4: Lapa, São Mateus do Sul

-- 2. CIDADES

INSERT INTO cidade (nome, cep, id_rota) VALUES
('Castro', '84165-000', 1),            -- ID 1
('Jaguariaíva', '84200-000', 1),       -- ID 2
('Carambeí', '84145-000', 1),          -- ID 3
('Arapoti', '84990-000', 1),           -- ID 4
('Ponta Grossa', '84000-000', 2),      -- ID 5
('Palmeira', '84130-000', 3),          -- ID 6
('Irati', '84500-000', 3),             -- ID 7
('Guarapuava', '85000-000', 3),        -- ID 8
('Lapa', '83750-000', 4),              -- ID 9
('São Mateus do Sul', '83900-000', 4); -- ID 10


-- 3. CLIENTES

INSERT INTO cliente (razao_social, cnpj, telefone, email, endereco, id_cidade) VALUES
-- Rota Norte (Cidades 1 a 4)
('Supermercado Silva & Cia', '11.111.111/0001-11', '42-3232-1001', 'compras@silvacastro.com', 'Rua Doutor Jorge, 150', 1),       -- ID 1
('Mercearia São José', '11.222.333/0001-44', '42-3232-4040', 'saojose@castromercados.com', 'Av. Bento Munhoz, 88', 1),        -- ID 2
('Mercado Holandês', '12.345.678/0001-90', '42-3231-5050', 'holandes@carambei.com.br', 'Avenida das Mães, 412', 3),          -- ID 3
('Supermercado Jaguariaíva', '22.333.444/0001-55', '43-3535-1200', 'compras@superjagua.com.br', 'Rua Prefeito Aldo, 50', 2),    -- ID 4
('Atacado Arapoti', '22.555.888/0001-99', '43-3557-3000', 'gerencia@atacadoarapoti.com', 'Rua Moacir, 1020', 4),            -- ID 5

-- Rota Local (Cidade 5)
('Supermercado Pontagrossense', '33.444.555/0001-66', '42-3222-2001', 'compras@superpg.com.br', 'Av. Carlos Cavalcanti', 5),   -- ID 6
('Mercado e Açougue Central', '33.666.777/0001-88', '42-3224-9090', 'central@pgmercados.com', 'Rua Balduíno Taques', 5),       -- ID 7
('Hipermercado Cidade Bella', '33.999.000/0001-12', '42-3225-7700', 'suprimentos@cidadebella.com', 'Av. Visconde de Taunay', 5), -- ID 8

-- Rota Leste (Cidades 6 a 8)
('Comercial Palmeira', '44.555.666/0001-77', '42-3252-3001', 'palmeira@comercial.com', 'Rua Conceição, 210', 6),             -- ID 9
('Supermercado Irati', '55.666.777/0001-88', '42-3422-1122', 'contato@superirati.com.br', 'Rua Vicente Machado', 7),         -- ID 10
('Atacado Guarapuava', '66.777.888/0001-99', '42-3623-4455', 'compras@atacadoguarapuava.com', 'Av. Manoel Ribas', 8),      -- ID 11

-- Rota Sul (Cidades 9 e 10)
('Mercearia Lapeana', '77.888.999/0001-00', '41-3642-1515', 'lapeana@lapamercados.com', 'Rua Tenente Henrique', 9),         -- ID 12
('Supermercado São Mateus', '88.999.000/0001-11', '42-3532-8899', 'saomateus@supermercado.com', 'Rua Ulisses Faria', 10);  -- ID 13


-- 4. FROTA DE VEÍCULOS

INSERT INTO veiculo (placa, modelo, capacidade_carga_kg) VALUES
('HR-1A01', 'Caminhonete HR', 1500.00),       -- ID 1
('BA-2B02', 'Caminhão 3/4 Delivery', 4000.00), -- ID 2
('TC-3C03', 'Caminhão Toco MB 1620', 8000.00), -- ID 3
('TR-4D04', 'Caminhão Truck Volvo', 14000.00); -- ID 4


-- 5. MOTORISTAS

INSERT INTO motorista (nome, cnh) VALUES
('Carlos Eduardo Silva', '12345678900'), -- ID 1
('João Paulo Ferreira', '09876543211'),  -- ID 2
('Marcos Antônio Souza', '45678912300'); -- ID 3


-- 6. PRODUTOS

INSERT INTO produto (nome, descricao, peso_kg, preco_unitario, qtd_estoque, qtd_avaria) VALUES
('Fardo Arroz 30kg', 'Fardo 6x5kg', 30.000, 145.00, 800, 0),      -- ID 1
('Fardo Feijão 10kg', 'Fardo 10x1kg', 10.000, 78.00, 600, 0),    -- ID 2
('Caixa Óleo 18kg', 'Caixa 20x900ml', 18.000, 115.00, 450, 0),    -- ID 3
('Caixa Leite 12.5kg', 'Caixa 12x1L', 12.500, 58.00, 900, 0),     -- ID 4
('Engradado Cerveja', 'Engradado 25kg', 25.000, 132.00, 350, 0), -- ID 5
('Caixa Guaraná 12.5kg', 'Caixa 6x2L', 12.500, 44.00, 500, 0);   -- ID 6


-- 7. PEDIDOS

INSERT INTO pedido (data_pedido, status, id_cliente) VALUES
-- Rota Norte (Clientes 1, 2, 3, 4)
(CURRENT_TIMESTAMP - INTERVAL '3 days', 'PENDENTE', 1), -- Pedido 1 (Castro)
(CURRENT_TIMESTAMP - INTERVAL '2 days', 'PENDENTE', 2), -- Pedido 2 (Castro)
(CURRENT_TIMESTAMP - INTERVAL '2 days', 'PENDENTE', 3), -- Pedido 3 (Carambeí)
(CURRENT_TIMESTAMP - INTERVAL '1 day', 'PENDENTE', 4),  -- Pedido 4 (Jaguariaíva)

-- Rota Local (Clientes 6, 7)
(CURRENT_TIMESTAMP - INTERVAL '2 days', 'PENDENTE', 6), -- Pedido 5 (Ponta Grossa)
(CURRENT_TIMESTAMP - INTERVAL '1 day', 'PENDENTE', 7),  -- Pedido 6 (Ponta Grossa)

-- Rota Leste (Clientes 9, 10)
(CURRENT_TIMESTAMP - INTERVAL '4 days', 'PENDENTE', 9), -- Pedido 7 (Palmeira)
(CURRENT_TIMESTAMP - INTERVAL '3 days', 'PENDENTE', 10); -- Pedido 8 (Irati)


-- 8. ITENS DOS PEDIDOS

INSERT INTO item_pedido (id_pedido, id_produto, quantidade) VALUES
-- Pedido 1 (Rota Norte): 30*30kg + 20*18kg = 1260kg
(1, 1, 30), -- ID Item 1
(1, 3, 20), -- ID Item 2

-- Pedido 2 (Rota Norte): 10*25kg = 250kg
(2, 5, 10), -- ID Item 3

-- Pedido 3 (Rota Norte): 15*30kg = 450kg
(3, 1, 15), -- ID Item 4

-- Pedido 4 (Rota Norte): 40*12.5kg = 500kg
(4, 6, 40), -- ID Item 5

-- Pedido 5 (Rota Local): 50*25kg = 1250kg
(5, 5, 50), -- ID Item 6

-- Pedido 6 (Rota Local): 20*30kg + 10*18kg = 780kg
(6, 1, 20), -- ID Item 7
(6, 3, 10), -- ID Item 8

-- Pedido 7 (Rota Leste): 25*30kg = 750kg
(7, 1, 25), -- ID Item 9

-- Pedido 8 (Rota Leste): 30*18kg = 540kg
(8, 3, 30); -- ID Item 10


-- 9. HISTÓRICO DE ROMANEIOS

-- Romaneio 1: Viagem para ROTA LESTE (id_rota: 3) no Caminhão 3/4 (Capacidade: 4000kg)
INSERT INTO romaneio (id_rota, id_veiculo, id_motorista, status)
VALUES (3, 2, 3, 'CONCLUIDO'); -- ID Romaneio 1

-- Associando apenas itens da ROTA LESTE (Itens 9 e 10)
INSERT INTO item_romaneio (id_romaneio, id_item_pedido, qtd_separada) VALUES
(1, 9, 25),  -- ID Item Romaneio 1 (750 kg - Pedido 7)
(1, 10, 30); -- ID Item Romaneio 2 (540 kg - Pedido 8)

-- Baixas do Romaneio 1: item_romaneio 1 entregue integralmente; item_romaneio 2 com 28 entregues e 2 avarias
CALL sp_registrar_baixa_item_romaneio(1, 25, 0);
CALL sp_registrar_baixa_item_romaneio(2, 28, 2);


-- Romaneio 2: Viagem para ROTA LOCAL (id_rota: 2) no Caminhão Toco (Capacidade: 8000kg)
INSERT INTO romaneio (id_rota, id_veiculo, id_motorista, status)
VALUES (2, 3, 2, 'EM_TRANSITO'); -- ID Romaneio 2

-- Associando apenas itens da ROTA LOCAL (Itens 6, 7 e 8)
INSERT INTO item_romaneio (id_romaneio, id_item_pedido, qtd_separada) VALUES
(2, 6, 50), -- ID Item Romaneio 3 (1250 kg - Pedido 5)
(2, 7, 20), -- ID Item Romaneio 4 (600 kg - Pedido 6)
(2, 8, 10); -- ID Item Romaneio 5 (180 kg - Pedido 6)

-- Atualizando status dos pedidos vinculados ao Romaneio 2 (em transporte)
UPDATE pedido SET status = 'EM_TRANSPORTE' WHERE id_pedido IN (5, 6);
