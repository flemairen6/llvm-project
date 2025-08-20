# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: mul r13, r21, r22
# CHECK: encoding: [0xed,0xaf,0x20,0xb2]
mul r13, r21, r22

# CHECK: mul 255, r21, r22
# CHECK: encoding: [0xff,0xaf,0x5c,0xb2]
mul 255, r21, r22
