# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: sxh r20
# CHECK: [0xf4,0x00]
sxh r20
