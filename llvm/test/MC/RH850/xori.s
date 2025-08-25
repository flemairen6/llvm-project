# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: xori 65226, r10, r11
# CHECK: encoding: [0xaa,0x5e,0xca,0xfe]
xori 65226, r10, r11
