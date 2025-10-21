# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: zxh r22
# CHECK: [0xd6,0x00]
zxh r22
