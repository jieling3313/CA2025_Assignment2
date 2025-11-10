.data
    .align 2
rsqrt_table_asm:
    # ... (?? .byte ??????) ...
    .byte 0x00, 0x00 # 0: 0x0000   C: (uint16_t)65536
    .byte 0x05, 0xB5 # 1: 0xB505   C: 46341
    .byte 0x00, 0x80 # 2: 0x8000   C: 32768
    .byte 0x82, 0x5A # 3: 0x5A82   C: 23170
    .byte 0x00, 0x40 # 4: 0x4000   C: 16384
    .byte 0x41, 0x2D # 5: 0x2D41   C: 11585
    .byte 0x00, 0x20 # 6: 0x2000   C: 8192
    .byte 0xA1, 0x16 # 7: 0x16A1   C: 5793
    .byte 0x00, 0x10 # 8: 0x1000   C: 4096
    .byte 0x50, 0x0B # 9: 0x0B50   C: 2896
    .byte 0x00, 0x08 # 10: 0x0800  C: 2048
    .byte 0xA8, 0x05 # 11: 0x05A8  C: 1448
    .byte 0x00, 0x04 # 12: 0x0400  C: 1024
    .byte 0xD4, 0x02 # 13: 0x02D4  C: 724
    .byte 0x00, 0x02 # 14: 0x0200  C: 512
    .byte 0x6A, 0x01 # 15: 0x016A  C: 362
    .byte 0x00, 0x01 # 16: 0x0100  C: 256
    .byte 0xB5, 0x00 # 17: 0x00B5  C: 181
    .byte 0x80, 0x00 # 18: 0x0080  C: 128
    .byte 0x5A, 0x00 # 19: 0x005A  C: 90
    .byte 0x40, 0x00 # 20: 0x0040  C: 64
    .byte 0x2D, 0x00 # 21: 0x002D  C: 45
    .byte 0x20, 0x00 # 22: 0x0020  C: 32
    .byte 0x17, 0x00 # 23: 0x0017  C: 23
    .byte 0x10, 0x00 # 24: 0x0010  C: 16
    .byte 0x0B, 0x00 # 25: 0x000B  C: 11
    .byte 0x08, 0x00 # 26: 0x0008  C: 8
    .byte 0x06, 0x00 # 27: 0x0006  C: 6
    .byte 0x04, 0x00 # 28: 0x0004  C: 4
    .byte 0x03, 0x00 # 29: 0x0003  C: 3
    .byte 0x02, 0x00 # 30: 0x0002  C: 2
    .byte 0x01, 0x00 # 31: 0x0001  C: 1
    
.text
# ===============================================
#  ???? (???)
# ===============================================
local_mulsi3:
    mv      t0, x0      # t0 = result = 0
mul_loop:
    beq     a1, x0, mul_end # while (b != 0)
    andi    t1, a1, 1
    beq     t1, x0, mul_skip_add
    add     t0, t0, a0
mul_skip_add:
    slli    a0, a0, 1
    srli    a1, a1, 1
    j       mul_loop
mul_end:
    mv      a0, t0      # return result
    ret
    
# ===============================================
#  ????: clz_asm
# ===============================================
.globl clz_asm
clz_asm:
    # (?????????????)
    bnez    a0, clz_asm_start
    li      a0, 32
    ret
clz_asm_start:
    mv      t0, a0
    li      t1, 0
    li      t3, 0xFFFF0000
    and     t2, t0, t3
    bnez    t2, clz_asm_skip16
    li      t3, 16
    add     t1, t1, t3
    slli    t0, t0, 16
clz_asm_skip16:
    li      t3, 0xFF000000
    and     t2, t0, t3
    bnez    t2, clz_asm_skip8
    li      t3, 8
    add     t1, t1, t3
    slli    t0, t0, 8
clz_asm_skip8:
    li      t3, 0xF0000000
    and     t2, t0, t3
    bnez    t2, clz_asm_skip4
    li      t3, 4
    add     t1, t1, t3
    slli    t0, t0, 4
clz_asm_skip4:
    li      t3, 0xC0000000
    and     t2, t0, t3
    bnez    t2, clz_asm_skip2
    li      t3, 2
    add     t1, t1, t3
    slli    t0, t0, 2
clz_asm_skip2:
    li      t3, 0x80000000
    and     t2, t0, t3
    bnez    t2, clz_asm_skip1
    addi    t1, t1, 1
clz_asm_skip1:
    mv      a0, t1
    ret
    
# ===============================================
#  ????: mul32_hi_asm
# ===============================================
.globl mul32_hi_asm
mul32_hi_asm:
    # (?????????????)
    addi    sp, sp, -28
    sw      ra, 24(sp)
    sw      s0, 20(sp)
    sw      s1, 16(sp)
    sw      s2, 12(sp)
    sw      s3, 8(sp)
    sw      s4, 4(sp)
    sw      s5, 0(sp)
    mv      s0, a0
    mv      s1, a1
    li      t0, 0xFFFF
    and     a0, s0, t0
    srli    s2, s0, 16
    and     a1, s1, t0
    srli    s3, s1, 16
    addi    sp, sp, -8
    sw      a0, 4(sp)
    sw      a1, 0(sp)
    jal     ra, local_mulsi3
    mv      t0, a0
    lw      a0, 4(sp)
    mv      a1, s3
    jal     ra, local_mulsi3
    mv      t1, a0
    mv      a0, s2
    lw      a1, 0(sp)
    jal     ra, local_mulsi3
    mv      t2, a0
    mv      a0, s2
    mv      a1, s3
    jal     ra, local_mulsi3
    mv      t3, a0
    addi    sp, sp, 8
    add     s4, t1, t2
    sltu    s5, s4, t1
    srli    t4, t0, 16
    add     t5, s4, t4
    sltu    t6, t5, s4
    srli    t5, t5, 16
    add     a0, t3, t5
    add     a0, a0, s5
    add     a0, a0, t6
    lw      ra, 24(sp)
    lw      s0, 20(sp)
    lw      s1, 16(sp)
    lw      s2, 12(sp)
    lw      s3, 8(sp)
    lw      s4, 4(sp)
    lw      s5, 0(sp)
    addi    sp, sp, 28
    ret

# ===============================================
#  ????: mul32_shr16_asm
#  [???]
# ===============================================
.globl mul32_shr16_asm
mul32_shr16_asm:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)   # ??? a
    sw      s1, 4(sp)   # [?] ??? b
    sw      s2, 0(sp)   # ??? lo
    
    mv      s0, a0      # s0 = a
    mv      s1, a1      # [?] s1 = b

    # C: hi = mul32_hi(a, b)
    # (a0=a, a1=b, ????? a0, a1)
    jal     ra, mul32_hi_asm
    mv      t0, a0      # t0 = hi
    
    # C: lo = mul32_lo(a, b)
    mv      a0, s0      # [??] ?? a
    mv      a1, s1      # [??] ?? b
    jal     ra, local_mulsi3
    mv      s2, a0      # s2 = lo
    
    # C: return (hi << 16) | (lo >> 16);
    slli    t0, t0, 16
    srli    s2, s2, 16
    or      a0, t0, s2
    
    lw      ra, 12(sp)
    lw      s0, 8(sp)
    lw      s1, 4(sp)
    lw      s2, 0(sp)
    addi    sp, sp, 16
    ret
    
# ===============================================
#  ????: mul32_shr17_asm
#  [???]
# ===============================================
.globl mul32_shr17_asm
mul32_shr17_asm:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)   # ??? a
    sw      s1, 4(sp)   # [?] ??? b
    sw      s2, 0(sp)   # ??? lo
    
    mv      s0, a0      # s0 = a
    mv      s1, a1      # [?] s1 = b

    # C: hi = mul32_hi(a, b)
    jal     ra, mul32_hi_asm
    mv      t0, a0      # t0 = hi
    
    # C: lo = mul32_lo(a, b)
    mv      a0, s0      # [??] ?? a
    mv      a1, s1      # [??] ?? b
    jal     ra, local_mulsi3
    mv      s2, a0      # s2 = lo
    
    # C: return (hi << 15) | (lo >> 17);
    slli    t0, t0, 15
    srli    s2, s2, 17
    or      a0, t0, s2
    
    lw      ra, 12(sp)
    lw      s0, 8(sp)
    lw      s1, 4(sp)
    lw      s2, 0(sp)
    addi    sp, sp, 16
    ret

# ===============================================
#  ???: fast_rsqrt_asm
# ===============================================
.globl fast_rsqrt_asm
fast_rsqrt_asm:
    # (?????????????)
    addi    sp, sp, -20
    sw      ra, 16(sp)
    sw      s0, 12(sp)
    sw      s1, 8(sp)
    sw      s2, 4(sp)
    sw      s3, 0(sp)
    mv      s0, a0
    beq     s0, x0, return_max_int
    li      t0, 1
    beq     s0, t0, return_q16_one
    jal     ra, clz_asm
    li      s2, 31
    sub     s2, s2, a0
    la      t0, rsqrt_table_asm
    slli    t1, s2, 1
    add     t0, t0, t1
    lhu     s1, 0(t0)
    li      t0, 1
    sll     t0, t0, s2
    blt     s0, t0, newton_loop
    li      t1, 31
    beq     s2, t1, y_next_is_zero_asm
    la      t0, rsqrt_table_asm
    addi    t1, s2, 1
    slli    t1, t1, 1
    add     t0, t0, t1
    lhu     t1, 0(t0)
    j       got_y_next_asm
y_next_is_zero_asm:
    li      t1, 0
got_y_next_asm:
    sub     t2, s1, t1
    li      t0, 1
    sll     t0, t0, s2
    sub     t3, s0, t0
    li      t0, 16
    blt     s2, t0, frac_shift_left_asm
    sub     t0, s2, t0
    srl     t4, t3, t0
    j       got_frac_asm
frac_shift_left_asm:
    sub     t0, t0, s2
    sll     t4, t3, t0
got_frac_asm:
    mv      a0, t2
    mv      a1, t4
    jal     ra, mul32_shr16_asm
    sub     s1, s1, a0
newton_loop:
    li      s3, 0
newton_loop_start:
    li      t0, 2
    beq     s3, t0, newton_loop_end
    mv      a0, s1
    mv      a1, s1
    jal     ra, local_mulsi3
    mv      t0, a0
    mv      a0, s0
    mv      a1, t0
    jal     ra, mul32_shr16_asm
    mv      t1, a0
    li      t2, 3
    slli    t2, t2, 16
    sub     t2, t2, t1
    mv      a0, s1
    mv      a1, t2
    jal     ra, mul32_shr17_asm
    mv      s1, a0
    addi    s3, s3, 1
    j       newton_loop_start
newton_loop_end:
    mv      a0, s1
    j       restore_regs
return_max_int:
    li      a0, -1
    j       restore_regs
return_q16_one:
    li      a0, 65536
restore_regs:
    lw      ra, 16(sp)
    lw      s0, 12(sp)
    lw      s1, 8(sp)
    lw      s2, 4(sp)
    lw      s3, 0(sp)
    addi    sp, sp, 20
    ret