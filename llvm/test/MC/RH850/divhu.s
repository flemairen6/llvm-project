# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: divhu r11, r12, r22
# CHECK: [0x82,0xb2,0xec,0x5f]
divhu r11, r12, r22
