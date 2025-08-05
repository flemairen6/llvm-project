# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: nop
# CHECK: [0x00,0x00]
nop
