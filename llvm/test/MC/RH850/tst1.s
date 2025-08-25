# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: tst1 4, 8234, r12
# CHECK: [0xcc,0xe7,0x2a,0x20]
tst1 4, 8234, r12

# CHECK: tst1 r23, [r11]
# CHECK: [0xf7,0x5f,0xe6,0x00]
tst1 r23, [r11]
