# 1. O que descobrimos sobre o firmware

Tudo aqui foi obtido lendo o arquivo `.bin` (Binwalk 3, Ghidra 12) e capturando o tráfego USB do app
oficial (USBPcap). Nada foi tirado de código-fonte da Sonicake.

## Arquivo `.bin`
- Contêiner com cabeçalho `HTFW`; a palavra em `0x08` é o tamanho do arquivo; a versão aparece em
  `0x80` (ex.: `V130`).
- A imagem de código começa em `0xA0`: **endereço da imagem = posição no arquivo − 0xA0**.
- Processador ARM Cortex-M (Thumb), base de carga 0. O início do chip tem uma ROM em `0x80000000`
  (funções externas "thunk" apontam para lá).
- O app aceita gravar um arquivo do mesmo tamanho com poucos bytes trocados (a versão da comunidade
  difere do oficial em 969 bytes). Não encontramos soma de verificação a recalcular.

## Protocolo USB
USB-MIDI com mensagens SysEx: `F0 21 25 7E 47 50 2D 32 <cmd> … F7`.
`cmd 0x11` = ler, `0x12` = gravar. Muitos campos vão em "nibbles" (4 bits por byte).

Códigos de ação dos footswitches (2 bytes, alto/baixo):

| Código | Ação | Código | Ação |
|---|---|---|---|
| 0001 | CTRL 1 | 000B | Patch + |
| 0002 | CTRL 2 | 000C | Patch − |
| 0003 | CTRL 3 | 000D / 000E / 000F | Patch A / B / C |
| 0005 | Looper | 0101 | Bank |
| 0006 | Drum | 0102 / 0103 | Drum Patch + / − |
| 0007 | Tuner | 0104 | EXP1 A/B |
| 0008 | TAP | 0107 | FS Mode (00 = Preset, 01 = Stomp) |
| 0009 / 000A | Bank + / − | | |

## Memória: a estrutura global "G"
`G = 0x2025A518` (RAM). Campos relevantes:

| Endereço | Conteúdo |
|---|---|
| `G+0x260` | máscara de blocos ligados (1 bit por bloco, 12 blocos) |
| `G+0x5E4..0x5E6` | estado (0/1) de CTRL 1/2/3 |
| `G+0x5E8 / 0x5EC / 0x5F0` | máscara de blocos de CTRL 1/2/3 (só os 12 bits baixos são usados) |
| `G+0x788..0x793` | modelo atual de cada bloco |
| `G+0x2A0 + bloco*0x3C` | 15 parâmetros (float) por bloco |
| `G+0x30 + modo*0x1A + posição` | tabela de ação dos footswitches (2 modos × 13 posições) |
| `G+0xA85`, `G+0xA89` | sinalizadores "aplicar estado ao DSP" |

Os 12 blocos: FX1, FX2, AMP, NR, CAB, EQ, MOD, DLY, RVB, VOL e outros.

## A rotina do CTRL
A função em `0x86CA` (194 bytes) é chamada pelo footswitch com `r0` = índice do CTRL (0, 1, 2).
No original ela faz, em essência: `máscara_blocos ^= máscara_do_CTRL` (inverte os blocos do CTRL),
inverte o estado do CTRL, avisa o app por USB e chama `0x8E22`.
Listagem anotada: [ctrl_original_listagem.txt](ctrl_original_listagem.txt).

Funções auxiliares:
- `0xC18C` — entra em seção crítica: lê o **PRIMASK** em `r0` e **desliga as interrupções**.
- `0xC194` — sai da seção crítica: **restaura o PRIMASK** com o valor recebido em `r0`.
- `0x8E22` — avisa o app do slot atual (e é o "retorno" da rotina).
- `0x109D6` — envia uma notificação ao app.

Nenhuma chamada direta (BL) à rotina `0x86CA` foi encontrada no arquivo; o despachador do footswitch
chega a ela por um caminho indireto. Mesmo assim, trocar o corpo da função tem efeito imediato.
