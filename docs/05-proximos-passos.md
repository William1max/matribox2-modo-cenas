# 5. Próximos passos

## Knobs e modelos por cena
Hoje a cena só liga/desliga blocos. Para guardar também modelos (`G+0x788..`) e os 15 parâmetros de
cada bloco (`G+0x2A0 + bloco*0x3C`) são necessários ~2,1 KB para 3 cenas, mais a BASE.

O problema é **onde guardar**. O que sabemos do mapa de memória:
- `G` vai até ~`G+0xAE0`.
- Em `0x2025AFF8` fica a estrutura de configurações globais (lida da flash na inicialização, com
  marca `0x5AA5`, 0x23C bytes) e há buffers de trabalho ao redor.
- Em `0x2025CFF8` há outra estrutura grande usada pelas rotinas de preset.
- Existe uma faixa de ~8 KB sem referência direta no código, mas **não dá para provar só lendo o
  código que ela esteja livre**.

## Sonda de memória (`src/sonda_memoria.s`)
Firmware de teste (substitui o modo cenas por um liga/desliga simples):
- CTRL 1 escreve um valor-teste em duas áreas candidatas (A = `0x2025CBF8`, B = `0x2025B800`).
- CTRL 2 só funciona se A estiver intacta; CTRL 3 só funciona se B estiver intacta.
- Se a pedaleira travar no CTRL 1, a área não é gravável.
Procedimento: pisar CTRL 1, usar a pedaleira e o app por alguns minutos (trocar presets, mexer em
knobs), depois pisar CTRL 2 e CTRL 3. Resultado: a ser documentado.

## Depois disso
- Cena = "foto" de knobs na RAM (perdida ao desligar), depois persistência no preset.
- LED por estado (BASE / cena) e aviso ao app.
- Um editor de cenas no PC (ideia futura).
