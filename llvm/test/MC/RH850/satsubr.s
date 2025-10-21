# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: satsubr r19, r27
# CHECK: [0x93,0xd8]
satsubr r19, r27
