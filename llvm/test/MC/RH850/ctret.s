# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: ctret
# CHECK: [0xe0,0x07,0x44,0x01]
ctret
