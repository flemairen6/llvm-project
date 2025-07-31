# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: # encoding: [0xab,0x61]
sub r11, r12
