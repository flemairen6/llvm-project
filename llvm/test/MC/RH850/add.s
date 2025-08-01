# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: add r11, r22
# CHECK: [0xcb,0xb1]
add r11, r22

# CHECK: add 14, r17
# CHECK: [0x4e,0x8a]
add 14, r17
