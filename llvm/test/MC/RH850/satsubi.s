# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: satsubi -310, r19, r27
# CHECK: [0x73,0xde,0xca,0xfe]
satsubi -310, r19, r27
