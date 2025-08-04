# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: encoding: [0x0c,0x00,0xed,0x9f]
clip.h r13, r19
