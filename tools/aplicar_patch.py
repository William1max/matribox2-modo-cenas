#!/usr/bin/env python3
"""Aplica o bloco de código montado sobre a rotina do CTRL de um firmware QME-100 V1.3.0.

Uso: python3 tools/aplicar_patch.py firmware_original.bin codigo.bin firmware_novo.bin

- Não altera o arquivo original; grava um arquivo novo.
- Só mexe em 194 bytes (imagem 0x86ca..0x878c = arquivo 0x876a..0x882c).
- Recusa se o trecho original não tiver a assinatura esperada.
- Testado apenas sobre a versão "WHITELED V1.3.0" da comunidade.
"""
import hashlib, sys

OFF_IMG = 0x86CA          # início da rotina na imagem
HDR = 0xA0                # arquivo = imagem + 0xA0
TAM = 194                 # tamanho da rotina original

def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    base, codigo, saida = sys.argv[1:]
    d = bytearray(open(base, "rb").read())
    cod = open(codigo, "rb").read()
    ini = OFF_IMG + HDR
    fim = ini + TAM
    orig = bytes(d[ini:fim])
    if orig[:4] != bytes.fromhex("2de9f047") or orig[-4:] != bytes.fromhex("00f04bbb"):
        sys.exit("ERRO: o trecho original não é o esperado. Firmware errado? Nada foi gravado.")
    if len(cod) > TAM:
        sys.exit(f"ERRO: código com {len(cod)} bytes; o limite é {TAM}.")
    novo = cod + b"\x00\xbf" * ((TAM - len(cod)) // 2)   # completa com NOP
    d[ini:fim] = novo
    open(saida, "wb").write(d)
    print("arquivo novo:", saida)
    print("bytes de código:", len(cod), "de", TAM)
    print("sha256:", hashlib.sha256(d).hexdigest())

main()
