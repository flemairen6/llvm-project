# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: mulu r13, r21, r22
# CHECK: encoding: [0xed,0xaf,0x22,0xb2]
mulu r13, r21, r22

# CHECK: mulu 255, r21, r22
# CHECK: encoding: [0xff,0xaf,0x5e,0xb2]
mulu 255, r21, r22
