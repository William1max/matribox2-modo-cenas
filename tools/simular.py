#!/usr/bin/env python3
"""Simula a rotina do CTRL no PC (Unicorn, ARM Cortex-M) antes de gravar na pedaleira.

Requer: pip install unicorn
Uso: python3 tools/simular.py firmware_novo.bin

Confere, a cada toque simulado: estado dos blocos, pilha, registradores preservados
e -- o mais importante -- se o PRIMASK (interrupções) termina restaurado.
Foi a ausência desse último teste que deixou passar o travamento das versões V0 e V1.
"""
import struct, sys
from unicorn import *
from unicorn.arm_const import *

G = 0x2025A518
imagem = open(sys.argv[1], "rb").read()[0xA0:]
mu = Uc(UC_ARCH_ARM, UC_MODE_THUMB | UC_MODE_MCLASS)
mu.mem_map(0, 0x400000); mu.mem_write(0, imagem[:0x400000])
mu.mem_map(0x20250000, 0x20000); mu.mem_map(0x20100000, 0x10000)
SP = 0x20108000
PRIMASK = {"v": 0}
REGS = (UC_ARM_REG_R4, UC_ARM_REG_R5, UC_ARM_REG_R6, UC_ARM_REG_R7,
        UC_ARM_REG_R8, UC_ARM_REG_R9, UC_ARM_REG_R10, UC_ARM_REG_R11)

w = lambda a, v: mu.mem_write(G + a, struct.pack("<I", v))
r = lambda a: struct.unpack("<I", mu.mem_read(G + a, 4))[0]

MASCARAS = [0x034, 0x0F4, 0x334]          # blocos de cada CTRL (exemplo)
for k, m in enumerate(MASCARAS):
    w(0x5E8 + 4 * k, m)
w(0x260, 0x2C3)                           # estado inicial dos blocos (BASE)
mu.mem_write(G + 0x5E4, b"\0\0\0\0")

def toque(idx):
    mu.reg_write(UC_ARM_REG_SP, SP); mu.reg_write(UC_ARM_REG_R0, idx); mu.reg_write(UC_ARM_REG_LR, 0x1001)
    for rn in REGS: mu.reg_write(rn, 0x11111111)
    salvos = [mu.reg_read(rn) for rn in REGS]
    info = {}
    def hook(uc, a, s, ud):
        if a == 0xC18C:        # entra na seção crítica: devolve PRIMASK antigo (0) em r0
            PRIMASK["v"] = 1; uc.reg_write(UC_ARM_REG_R0, 0); uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR) | 1)
        if a == 0xC194:        # sai: restaura PRIMASK com o valor recebido em r0
            PRIMASK["v"] = uc.reg_read(UC_ARM_REG_R0) & 1; uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR) | 1)
        if a == 0x8E22:        # fim da rotina (chamada final do original)
            info["sp"] = uc.reg_read(UC_ARM_REG_SP)
            info["regs"] = [uc.reg_read(rn) for rn in REGS] == salvos
            uc.emu_stop()
    h = mu.hook_add(UC_HOOK_CODE, hook)
    try:
        mu.emu_start(0x86CA | 1, 0, count=3000)
    except UcError as e:
        print("ERRO de emulação:", e); return
    mu.hook_del(h)
    print("toque CTRL%d -> blocos=%03x estados=%s | pilha_ok=%s regs_ok=%s PRIMASK_final=%d (0 = ok)" % (
        idx + 1, r(0x260), mu.mem_read(G + 0x5E4, 3).hex(), info["sp"] == SP, info["regs"], PRIMASK["v"]))

for s in (0, 1, 2, 2, 1, 1, 0, 0, 2):
    toque(s)
