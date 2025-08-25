# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: subr r11, r12
# CHECK: [0x8b,0x61]
subr r11, r12
