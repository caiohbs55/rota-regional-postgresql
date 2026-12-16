# Rota Regional — Modelagem e Regras de Negócio em PostgreSQL

Projeto de banco de dados relacional desenvolvido para o **Atacadista Rota Regional**, distribuidora de mantimentos que atende mercados e estabelecimentos em diferentes cidades e zonas logísticas da região (como Ponta Grossa, Castro, Jaguariaíva, Carambeí, Arapoti, Palmeira, Irati, Guarapuava, Lapa e São Mateus do Sul).

## Contexto e problema
A operação logística da empresa enfrentava controles manuais e sistemas legados que geravam três gargalos críticos:
- **Risco de sobrecarga nos veículos:** dificuldade de acompanhar o peso acumulado da carga antes da saída, elevando custos com manutenção e risco de autuações.
- **Cruzamento de rotas e falhas de separação:** pedidos de uma região podiam ser alocados em viagens destinadas a outras rotas ou esquecidos na montagem.
- **Baixas parciais e avarias sem rastreio adequado:** divergências entre o que foi separado e o que chegou ao cliente dificultavam o controle do estoque disponível, das avarias e do faturamento.

## Abordagem da solução
O banco de dados foi modelado em **PostgreSQL** para centralizar a consistência dos dados e impor validações diretamente no nível do SGBD, impedindo que estados inválidos (como excesso de peso, mistura de rotas ou baixas inconsistentes) sejam gravados.

## Documentação do projeto
- [Regras de Negócio e Validações](docs/regras-de-negocio.md) — detalhamento das regras `RN01` a `RN04` e dos cenários testados.
- [Modelo Entidade-Relacionamento (MER)](docs/modelagem-mer.md) — entidades, cardinalidades, estrutura lógica e dicionário de dados.

## Estrutura do repositório
- `sql/`: scripts de definição de estrutura/regras (`DDL`), carga de dados fictícios (`DML`) e consultas/demonstrações (`DQL`).
- `docs/`: documentação técnica em Markdown e relatório/diagramas do projeto.

> **Nota sobre dados:** os registros de clientes, CNPJs, CNHs, contatos, pedidos e viagens utilizados nos scripts de teste são fictícios e destinados exclusivamente à simulação do cenário.