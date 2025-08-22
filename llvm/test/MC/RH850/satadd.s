# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: satadd r19, r27
# CHECK: [0xd3,0xd8]
satadd r19, r27

# CHECK: satadd 10, r26
# CHECK: [0x2a,0xd2]
satadd 10, r26

# CHECK: satadd r19, r27, r14
# CHECK: [0xf3,0xdf,0xba,0x73]
satadd r19, r27, r14
