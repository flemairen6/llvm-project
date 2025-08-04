# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: clip.bu r13, r19
# CHECK: [0x0a,0x00,0xed,0x9f]
clip.bu r13, r19
