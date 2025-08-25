# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: zxb r21
# CHECK: [0x95,0x00]
zxb r21
