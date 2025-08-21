# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: encoding: [0xcc,0x67,0x79,0x00]
not1 4, 121, r12

# CHECK: encoding: [0xeb,0x67,0xe2,0x00]
not1 r11, [r12]
