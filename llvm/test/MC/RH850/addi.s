# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: addi -8531, r0, r7
# CHECK: [0xad,0xde,0x00,0x3e]
addi -8531, r0, r7
