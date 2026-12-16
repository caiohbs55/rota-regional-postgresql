# Regras de Negócio — Rota Regional

As regras abaixo traduzem as necessidades operacionais da logística de distribuição em critérios objetivos garantidos pelo banco de dados.

## RN01 — Bloqueio por Excesso de Carga (Capacidade Útil)
- **Objetivo:** impedir que um romaneio (viagem) ultrapasse a capacidade máxima de carga útil do veículo designado.
- **Comportamento esperado:** ao tentar alocar um item no romaneio, o sistema calcula o peso acumulado da carga e bloqueia a operação caso o novo total supere o limite suportado pelo veículo, mantendo o peso anterior intacto.
- **Exemplo de validação:** um romaneio na Rota Norte com veículo de capacidade de `1.500 kg` recebe cargas de `900 kg` e `360 kg` (totalizando `1.260 kg`); uma nova tentativa de `500 kg` elevaria o total para `1.760 kg` e é recusada.

## RN02 — Validação de Rota e Roteamento
- **Objetivo:** garantir que cada romaneio contenha apenas pedidos pertencentes à mesma rota de destino da viagem.
- **Comportamento esperado:** antes de confirmar a inclusão de um item no romaneio, o sistema confronta a rota do romaneio com a rota associada à cidade do cliente do pedido. Se houver divergência regional (por exemplo, pedido da *Rota Local* em viagem da *Rota Norte*), a alocação é bloqueada.

## RN03 — Logística Reversa e Entregas Parciais
- **Objetivo:** lidar com diferenças entre a quantidade separada para entrega e o que efetivamente foi aceito pelo cliente no destino.
- **Comportamento esperado:** no registro da baixa de um item do romaneio, a soma das unidades entregues com as unidades avariadas/devolvidas deve corresponder à quantidade separada. Quando há avaria, as unidades avariadas são contabilizadas separadamente no saldo de avarias do produto e o pedido reflete entrega parcial.
- **Exemplo de validação:** de `50` unidades separadas, `48` são entregues e `2` sofrem avaria no percurso; o estoque disponível cai em `50` unidades, o saldo de avarias aumenta em `2` e o pedido passa a `PARCIALMENTE_ENTREGUE`.

## RN04 — Ajuste Dinâmico de Faturamento
- **Objetivo:** assegurar que o valor final cobrado ou considerado na conclusão do pedido reflita as quantidades efetivamente entregues, descontando avarias/não entregas.
- **Comportamento esperado:** o encerramento e a leitura financeira do pedido consideram o resultado efetivo da entrega em vez de assumir integralmente a quantidade originalmente solicitada quando ocorrem divergências.

## Evoluções previstas para o projeto
- Registro de histórico de tentativas bloqueadas (excesso de peso ou cruzamento de rota) para auditoria e análise operacional.
- Controle mais detalhado de equipe de apoio/ajudantes por viagem e integração com registro móvel de ocorrências na entrega.