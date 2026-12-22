# 3. O travamento das versões V0 e V1 (e a correção na V2)

## Sintoma
Com as versões V0 e V1 gravadas, **a pedaleira congelava ao pisar em qualquer CTRL**; era preciso
reiniciar (e às vezes usar o modo de atualização forçada). O firmware original da comunidade, sem
patch, funcionava — logo a falha era do patch.

## Hipótese errada
Suspeitamos primeiro dos bits que a V0 guardava na parte alta da máscara de blocos. A V1 corrigiu isso
(máscara sempre limpa) e **continuou travando**.

## Causa real
A rotina original envolve a alteração do estado com:

```
bl 0xC18C        ; entra em seção crítica -> devolve o PRIMASK antigo em r0
...              ; altera o estado
bl 0xC194        ; sai -> restaura o PRIMASK com o valor que está em r0
```

O patch fazia `movs r0, #1` **antes** de `bl 0xC194`. Isso gravava PRIMASK = 1 — **interrupções
desligadas para sempre**. Sem interrupções o processador não atende USB nem botões e a pedaleira
"trava", sem nunca dar erro.

## Correção (V2)
Guardar o retorno de `0xC18C` e devolvê-lo a `0xC194`:

```
bl  f_c18c
mov r4, r0        ; guarda o PRIMASK antigo
...
mov r0, r4        ; devolve o mesmo valor
bl  f_c194
```

## Por que a simulação não pegou
No simulador, as funções `0xC18C`/`0xC194` tinham sido trocadas por atalhos que só "voltavam",
então o valor errado em `r0` não tinha efeito. **Lição:** ao simular, reproduza o que essas funções
fazem e confira o PRIMASK no final de cada toque. `tools/simular.py` faz essa checagem.
