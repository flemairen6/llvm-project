# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: shr 14, r23
# CHECK: [0x8e,0xba]
shr 14, r23

# CHECK: shr r12, r23
# CHECK: [0xec,0xbf,0x80,0x00]
shr r12, r23

# CHECK: shr r12, r23, r14
# CHECK: [0xec,0xbf,0x82,0x70]
shr r12, r23, r14
