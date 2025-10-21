# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: divq r11, r12, r22
# CHECK: [0xec,0x5f,0xfc,0xb2]
divq r11, r12, r22
