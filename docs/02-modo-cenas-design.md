# 2. Design do Modo Cenas

Inspirado no comportamento do Smart Box CFW (BASE + cenas), adaptado a **três** footswitches:

| Estado | Como se chega |
|---|---|
| **BASE** | estado normal do preset |
| **Cena 1 / 2 / 3** | pisar CTRL 1 / 2 / 3 |
| volta à **BASE** | pisar de novo o CTRL da cena ativa |

Regras (V2):
- Cada cena **liga/desliga** o conjunto de blocos do respectivo CTRL, configurado no app em *CTRL Settings*.
- Ao entrar numa cena a partir da BASE, o estado atual dos blocos é guardado como **BASE**.
- A cena aplica seus blocos por **substituição** (não soma): primeiro limpa os blocos de qualquer CTRL,
  depois liga os da cena.
- Voltar à BASE restaura o estado guardado dos blocos controlados pelos CTRL; blocos fora de qualquer
  CTRL não são tocados.

## Onde o estado é guardado (sem memória extra)
- `G+0x260` continua sendo uma máscara limpa de 12 bits (o resto do firmware lê esse valor).
- A **BASE** vai nos 16 bits altos da máscara do CTRL 1 (`G+0x5E8`); o firmware só usa os 12 baixos.
- A **cena ativa** é indicada pelos três bytes de estado `G+0x5E4..0x5E6` (só um fica em 1).

## Teste prático (hardware)
1. Preset com blocos diferentes em cada CTRL, todos desligados na BASE.
2. Pisar CTRL 1: blocos da cena 1 ligam.
3. Pisar CTRL 2 sem desfazer o 1: os da cena 1 **desligam** e os da cena 2 ligam.
4. Pisar CTRL 2 de novo: tudo volta à BASE. ✔ Confirmado na Matribox II.

Limitações da V2: o LED não muda e o app do PC não é avisado (o patch omite as notificações do
original para caber nos 194 bytes). O som é controlado pela pedaleira.
