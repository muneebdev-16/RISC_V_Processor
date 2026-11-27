addi x1, x0, 5
addi x2, x0, 3
add  x3, x1, x2
sub  x4, x1, x2
and  x5, x1, x2
or   x6, x1, x2
xor  x7, x1, x2
addi x0, x0, 5
sw   x3, 0(x0)
lw   x8, 0(x0)
beq  x3, x8, skip1
addi x9, x0, 99
skip1:
addi x9, x0, 1
slli x10, x1, 2
srli x11, x10, 1
addi x12, x0, -8
srai x13, x12, 1
slt  x14, x12, x1
sltu x15, x12, x1
lui  x16, 0x12345
auipc x17, 1
addi x18, x0, 0
addi x19, x0, 5
loop:
add  x18, x18, x19
addi x19, x19, -1
bne  x19, x0, loop
jal  x20, skip2
addi x21, x0, 99
skip2:
addi x21, x0, 7
auipc x22, 0
addi x22, x22, 16
jalr x23, 0(x22)
addi x24, x0, 99
skip3:
addi x24, x0, 9
addi x25, x0, -1
sb   x25, 4(x0)
lbu  x26, 4(x0)
lb   x27, 4(x0)
sh   x25, 8(x0)
lhu  x28, 8(x0)
lh   x29, 8(x0)
blt  x12, x1, skip4
addi x30, x0, 99
skip4:
addi x30, x0, 2
bgeu x12, x1, skip5
addi x31, x0, 99
skip5:
addi x31, x0, 3
end:
jal  x0, end
