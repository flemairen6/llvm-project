# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: encoding: [0x98,0xd6,0xbe,0x00]
ori 190, r24, r26
