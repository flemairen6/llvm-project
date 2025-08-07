# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: divqu r11, r12, r22
# CHECK: [0xec,0x5f,0xfe,0xb2]
divqu r11, r12, r22
