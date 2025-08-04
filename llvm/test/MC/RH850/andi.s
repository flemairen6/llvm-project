# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: andi 57005, r7, r12
# CHECK: [0xad,0xde,0xc7,0x66]
andi 57005, r7, r12

# CHECK: andi 65535, r7, r12
# CHECK: [0xff,0xff,0xc7,0x66]
andi 65535, r7, r12
