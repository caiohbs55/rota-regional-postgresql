# Modelo Entidade-Relacionamento (MER) — Rota Regional

A modelagem organiza o fluxo logístico desde a definição geográfica das rotas até a montagem dos romaneios e a conferência das entregas.

## Diagrama do MER

![Diagrama do Modelo Entidade-Relacionamento — Rota Regional](mer_rota_regional.png)



## Visão das entidades e seus papéis
- **ROTA:** agrupa regiões/zonas de entrega (ex.: *Rota Norte*, *Rota Local*, *Rota Leste*, *Rota Sul*).
- **CIDADE:** representa os municípios atendidos e vincula cada cidade a uma `ROTA`.
- **CLIENTE:** armazena os estabelecimentos atendidos (mercados, mercearias, hipermercados) e sua localização em uma `CIDADE`.
- **PEDIDO:** registra as solicitações de compra feitas por um `CLIENTE` e o estágio do pedido (`PENDENTE`, `EM_TRANSPORTE`, `ENTREGUE`, `PARCIALMENTE_ENTREGUE`, `CANCELADO`).
- **PRODUTO:** contém os itens comercializados, com peso unitário, preço unitário, saldo em estoque disponível e saldo em estoque de avarias.
- **ITEM_PEDIDO:** liga um `PEDIDO` a um `PRODUTO` com a quantidade solicitada.
- **VEICULO:** descreve os veículos da frota e sua capacidade máxima de carga em quilogramas.
- **MOTORISTA:** registra os condutores responsáveis pelas viagens.
- **ROMANEIO:** representa a viagem/carga planejada para uma `ROTA`, um `VEICULO` e um `MOTORISTA`, acompanhando status e peso total acumulado.
- **ITEM_ROMANEIO:** detalha os itens de pedido alocados em um `ROMANEIO`, separando quantidade separada, quantidade entregue e quantidade avariada.

## Mapeamento Relacional

Abaixo está o mapeamento das tabelas e atributos do esquema relacional, destacando as chaves primárias (**PK**) e chaves estrangeiras (**FK**):

- **ROTA:** `id_rota` (PK), `nome`
- **CIDADE:** `id_cidade` (PK), `nome`, `cep`, `id_rota` (FK -> `ROTA.id_rota`)
- **CLIENTE:** `id_cliente` (PK), `razao_social`, `cnpj`, `telefone`, `email`, `endereco`, `id_cidade` (FK -> `CIDADE.id_cidade`)
- **MOTORISTA:** `id_motorista` (PK), `nome`, `cnh`
- **VEICULO:** `id_veiculo` (PK), `placa`, `modelo`, `capacidade_carga_kg`
- **PRODUTO:** `id_produto` (PK), `nome`, `descricao`, `peso_kg`, `preco_unitario`, `qtd_estoque`, `qtd_avaria`
- **PEDIDO:** `id_pedido` (PK), `data_pedido`, `status`, `id_cliente` (FK -> `CLIENTE.id_cliente`)
- **ITEM_PEDIDO:** `id_item_pedido` (PK), `id_pedido` (FK -> `PEDIDO.id_pedido`), `id_produto` (FK -> `PRODUTO.id_produto`), `quantidade`
- **ROMANEIO:** `id_romaneio` (PK), `data_saida`, `status`, `peso_total_kg`, `id_rota` (FK -> `ROTA.id_rota`), `id_veiculo` (FK -> `VEICULO.id_veiculo`), `id_motorista` (FK -> `MOTORISTA.id_motorista`)
- **ITEM_ROMANEIO:** `id_item_romaneio` (PK), `id_romaneio` (FK -> `ROMANEIO.id_romaneio`), `id_item_pedido` (FK -> `ITEM_PEDIDO.id_item_pedido`), `qtd_separada`, `qtd_entregue`, `qtd_avaria`

## Principais relacionamentos e cardinalidades
- **Rota ↔ Cidade (1:N):** uma rota engloba várias cidades; cada cidade pertence a uma rota.
- **Cidade ↔ Cliente (1:N):** uma cidade pode ter vários clientes; cada cliente está vinculado a uma cidade.
- **Cliente ↔ Pedido (1:N):** um cliente pode realizar vários pedidos; cada pedido pertence a um único cliente.
- **Pedido ↔ Produto via Item_Pedido (N:M):** um pedido pode conter vários produtos e um produto pode constar em vários pedidos.
- **Rota ↔ Romaneio (1:N):** uma rota pode ter vários romaneios ao longo do tempo; cada romaneio atende a uma rota.
- **Veículo ↔ Romaneio (1:N):** um veículo pode realizar vários romaneios; cada romaneio é atribuído a um veículo.
- **Motorista ↔ Romaneio (1:N):** um motorista pode assumir vários romaneios; cada romaneio tem um motorista designado.
- **Romaneio ↔ Item_Pedido via Item_Romaneio (N:M):** um romaneio agrupa itens de pedidos e um item de pedido pode ser acompanhado na separação e entrega.

## Integridade e restrições centrais
- **Chaves primárias e estrangeiras:** garantem que pedidos, cidades, clientes, produtos e romaneios mantenham vínculos válidos, bloqueando a exclusão de registros de referência que já possuem histórico associado.
- **Regras de domínio:** impedem valores inválidos como capacidade de veículo ou peso unitário zerados/negativos, quantidades negativas ou status fora dos estados previstos.
