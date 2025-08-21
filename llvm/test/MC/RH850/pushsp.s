# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: encoding: [0xf8,0x47,0x60,0xd1]
pushsp r24, r26
