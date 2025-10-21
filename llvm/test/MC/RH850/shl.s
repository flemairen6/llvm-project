# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: shl 14, r23
# CHECK: [0xce,0xba]
shl 14, r23

# CHECK: shl r12, r23
# CHECK: [0xec,0xbf,0xc0,0x00]
shl r12, r23

# CHECK: shl r12, r23, r14
# CHECK: [0xec,0xbf,0xc2,0x70]
shl r12, r23, r14
