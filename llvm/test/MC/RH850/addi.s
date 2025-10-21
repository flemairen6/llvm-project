# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: addi -8531, r0, r7
# CHECK: [0x00,0x3e,0xad,0xde]
addi -8531, r0, r7
