# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: clip.hu r13, r19
# CHECK: [0xed,0x9f,0x1c,0x00]
clip.hu r13, r19
