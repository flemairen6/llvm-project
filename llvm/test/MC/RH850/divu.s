# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: divu r11, r12, r22
# CHECK: [0xc2,0xb2,0xec,0x5f]
divu r11, r12, r22
