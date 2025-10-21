# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: sar r19, r27
# CHECK: [0xf3,0xdf,0xa0,0x00]
sar r19, r27

# CHECK: sar 10, r26
# CHECK: [0xaa,0xd2]
sar 10, r26

# CHECK: sar r19, r27, r14
# CHECK: [0xf3,0xdf,0xa2,0x70]
sar r19, r27, r14
