# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: bsh r18, r22
# CHECK: [0x42,0xb3,0xe0,0x97]
bsh r18, r22
