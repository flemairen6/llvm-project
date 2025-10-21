# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: bsw r11, r12
# CHECK: [0xe0,0x5f,0x44,0x63]
bsw r11, r12
