# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: set1 4, 8234, r12
# CHECK: [0xcc,0x27,0x2a,0x20]
set1 4, 8234, r12

# CHECK: set1 r23, [r11]
# CHECK: [0xf7,0x5f,0xe0,0x00]
set1 r23, [r11]
