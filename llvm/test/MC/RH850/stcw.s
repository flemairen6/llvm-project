# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: encoding: [0xec,0x07,0x7a,0x43]
stc.w r8, [r12]
