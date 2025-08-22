# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: [0xfb,0x77,0xc4,0x88]
rotl 27, r14, r17

# CHECK: [0xf5,0x77,0xc6,0x88]
rotl r21, r14, r17
