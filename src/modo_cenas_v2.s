    .syntax unified
    .thumb
    .text
    .global start
    .thumb_func
start:
    push.w  {r4-r11,lr}
    .hword  0x4d4d                    @ ldr r5,[pc,#0x134]  = G
    sub     sp, #4
    mov     r6, r0                    @ idx
    add.w   r7, r5, r6, lsl #2
    add.w   r8, r5, r6                @ G+idx
    ldr.w   r4, [r5, #0x260]          @ old mask (stays a clean 12-bit value)
    ldr.w   r11, [r5, #0x5e8]         @ mask word 0 (high 16 bits = saved BASE)
    ldr.w   r1, [r5, #0x5ec]
    ldr.w   r2, [r5, #0x5f0]
    orr.w   r0, r11, r1
    orrs    r0, r2
    ubfx    r9, r0, #0, #12           @ U = union of the 3 scene masks
    ldr.w   r10, [r7, #0x5e8]
    ubfx    r10, r10, #0, #12         @ M = pressed scene mask
    ldrb.w  r0, [r5, #0x5e4]
    ldrb.w  r1, [r5, #0x5e5]
    ldrb.w  r2, [r5, #0x5e6]
    orrs    r3, r0, r1
    orrs    r3, r2                    @ r3 != 0 : some scene is active
    ldrb.w  r1, [r8, #0x5e4]
    cbnz    r1, 2f                    @ this scene already active -> restore
    @ ---- activate scene ----
    cbnz    r3, 1f                    @ another scene active: keep saved BASE
    ubfx    r0, r11, #0, #16
    ubfx    r1, r4, #0, #12
    orr.w   r0, r0, r1, lsl #16
    str.w   r0, [r5, #0x5e8]          @ save BASE
1:  bic.w   r2, r4, r9
    ubfx    r2, r2, #0, #12
    orr.w   r0, r2, r10
    movs    r11, #1
    b       3f
2:  @ ---- restore BASE ----
    ubfx    r0, r11, #16, #12
    and.w   r0, r0, r9
    bic.w   r2, r4, r9
    ubfx    r2, r2, #0, #12
    orrs    r0, r2
    movs    r11, #0
3:  str.w   r0, [r5, #0x260]
    movs    r0, #0
    strb.w  r0, [r5, #0x5e4]
    strb.w  r0, [r5, #0x5e5]
    strb.w  r0, [r5, #0x5e6]
    strb.w  r11, [r8, #0x5e4]         @ state of pressed CTRL = scene active
    bl      f_c18c
    mov     r4, r0
    movs    r1, #1
    strb.w  r1, [r5, #0xa85]
    strb.w  r1, [r5, #0xa89]
    mov     r0, r4
    bl      f_c194
    movs    r0, #1
    add     sp, #4
    pop.w   {r4-r11,lr}
    b.w     f_8e22
