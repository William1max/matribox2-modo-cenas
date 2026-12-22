    .syntax unified
    .thumb
    .global _start
_start:
    push.w  {r4-r8,lr}
    .hword  0x4d4d              @ ldr r5,=G (literal original)
    mov     r6, r0
    add.w   r7, r5, r6, lsl #2
    add.w   r8, r5, r6
    movw    r2, #0xcbf8         @ A = 0x2025cbf8
    movt    r2, #0x2025
    movw    r3, #0xb800         @ B = 0x2025b800
    movt    r3, #0x2025
    movw    r1, #0xa511         @ magic 0x5ce9a511
    movt    r1, #0x5ce9
    cmp     r6, #0
    bne     1f
    str     r1, [r2]
    str     r1, [r3]
    b       tog
1:  cmp     r6, #1
    bne     2f
    ldr     r0, [r2]
    cmp     r0, r1
    bne     skip
    b       tog
2:  ldr     r0, [r3]
    cmp     r0, r1
    bne     skip
tog:
    ldr.w   r0, [r5, #0x260]
    ldr.w   r1, [r7, #0x5e8]
    eors    r0, r1
    str.w   r0, [r5, #0x260]
    ldrb.w  r0, [r8, #0x5e4]
    cmp     r0, #0
    ite     eq
    moveq   r0, #1
    movne   r0, #0
    strb.w  r0, [r8, #0x5e4]
    bl      f_c18c
    mov     r4, r0
    movs    r1, #1
    strb.w  r1, [r5, #0xa85]
    strb.w  r1, [r5, #0xa89]
    mov     r0, r4
    bl      f_c194
skip:
    movs    r0, #1
    pop.w   {r4-r8,lr}
    b.w     f_8e22
