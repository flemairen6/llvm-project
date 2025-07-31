# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: encoding: [0xed,0xa8]
mulh r13, r21

# CHECK: encoding: [0xeb,0x90]
mulh r11, r18
