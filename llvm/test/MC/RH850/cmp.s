# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: cmp r11, r22
# CHECK: [0xeb,0xb1]
cmp r11, r22

# CHECK: cmp 14, r17
# CHECK: [0x6e,0x8a]
cmp 14, r17
