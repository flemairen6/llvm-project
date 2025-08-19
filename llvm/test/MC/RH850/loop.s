# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: loop r8, 186
# CHECK: encoding: [0xe8,0x06,0xbb,0x00]
loop r8, 186
