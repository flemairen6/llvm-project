# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: # encoding: [0xcc,0x9f,0x46,0x00]
clr1 3, 70, r12

# CHECK: encoding: [0xec,0x97,0xe4,0x00]
clr1 r12, r18
