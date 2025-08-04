# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: encoding: [0x60,0xf1,0xff,0xff]
cll
