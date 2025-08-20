# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: mulhi 1022, r10, r23
# CHECK: encoding: [0xea,0xbe,0xfe,0x03]
mulhi 1022, r10, r23
