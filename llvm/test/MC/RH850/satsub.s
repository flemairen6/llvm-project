# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: satsub r19, r27
# CHECK: [0xb3,0xd8]
satsub r19, r27

# CHECK: satsub r19, r27, r14
# CHECK: [0xf3,0xdf,0x9a,0x73]
satsub r19, r27, r14
