# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: div r11, r12, r22
# CHECK: [0xc0,0xb2,0xec,0x5f]
div r11, r12, r22
