# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: hsw r18, r22
# CHECK: [0xe0,0x97,0x44,0xb3]
hsw r18, r22
