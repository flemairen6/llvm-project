# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: hsh r18, r22
# CHECK: [0xe0,0x97,0x46,0xb3]
hsh r18, r22
