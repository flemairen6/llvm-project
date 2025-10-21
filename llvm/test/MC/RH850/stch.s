# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: encoding: [0xec,0x07,0x76,0x43]
stc.h r8, [r12]
