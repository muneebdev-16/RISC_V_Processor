# test2.asm - covers the 10 instructions missing from test1
addi  x1, x0, 12        # x1 = 12
addi  x2, x0, 3         # x2 = 3
addi  x3, x0, -16       # x3 = 0xFFFFFFF0
sll   x4, x1, x2        # 12 << 3 = 96 (0x60)
srl   x5, x3, x2        # logical shift  -> 0x1FFFFFFE
sra   x6, x3, x2        # arithmetic     -> 0xFFFFFFFE
slti  x7, x3, 0         # -16 < 0 signed -> 1
sltiu x8, x3, 5         # 0xFFFFFFF0 < 5 unsigned -> 0
xori  x9, x1, 10        # 12 ^ 10 = 6
ori   x10, x1, 3        # 12 | 3  = 15
andi  x11, x1, 4        # 12 & 4  = 4
slt   x12, x1, x1       # equal numbers -> 0
addi  x13, x0, 0
bge   x1, x2, L1        # 12 >= 3 taken
addi  x13, x13, 99      # skipped
L1:
addi  x13, x13, 1       # x13 = 1
bge   x3, x1, L2        # -16 >= 12 false, NOT taken
addi  x14, x0, 5        # executes, x14 = 5
L2:
bltu  x1, x3, L3        # 12 < 0xFFFFFFF0 unsigned, taken
addi  x15, x0, 99       # skipped
L3:
addi  x15, x15, 7       # x15 = 7
bltu  x3, x1, L4        # NOT taken
addi  x16, x0, 8        # executes, x16 = 8
L4:
blt   x3, x1, L5        # -16 < 12 signed, taken
addi  x17, x0, 99       # skipped
L5:
addi  x17, x17, 9       # x17 = 9
addi  x18, x0, 31
sll   x19, x2, x18      # 3 << 31 = 0x80000000
sra   x20, x19, x18     # -> 0xFFFFFFFF
srl   x21, x19, x18     # -> 1
lui   x22, 0x80000      # 0x80000000
addi  x23, x22, -1      # 0x7FFFFFFF
addi  x24, x23, 1       # overflow -> 0x80000000
end:
jal   x0, end
