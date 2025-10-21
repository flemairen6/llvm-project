# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: sxb r19
# CHECK: [0xb3,0x00]
sxb r19
