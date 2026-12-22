#!/usr/bin/env bash
# Monta um .s em um bloco de código para a rotina do CTRL (endereço 0x86ca da imagem).
# Requer: binutils-arm-none-eabi  (Ubuntu/WSL: sudo apt install binutils-arm-none-eabi)
# Uso: tools/montar.sh src/modo_cenas_v2.s saida.bin
set -e
IN="$1"; OUT="$2"
[ -n "$IN" ] && [ -n "$OUT" ] || { echo "uso: $0 arquivo.s saida.bin"; exit 1; }
T=$(mktemp -d)
arm-none-eabi-as -mcpu=cortex-m7 -mthumb "$IN" -o "$T/a.o"
# 0xc18d / 0xc195 / 0x8e23 = funções do firmware (c18c, c194, 8e22) com o bit Thumb ligado
arm-none-eabi-ld -Ttext=0x86ca --defsym f_c18c=0xc18d --defsym f_c194=0xc195 --defsym f_8e22=0x8e23 \
    "$T/a.o" -o "$T/a.elf" 2>/dev/null
arm-none-eabi-objcopy -O binary "$T/a.elf" "$OUT"
echo "código montado: $(stat -c %s "$OUT") bytes (limite: 194)"
