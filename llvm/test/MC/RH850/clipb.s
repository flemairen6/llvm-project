# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: clip.b r13, r19
# CHECK: [0xed,0x9f,0x08,0x00]
clip.b r13, r19
