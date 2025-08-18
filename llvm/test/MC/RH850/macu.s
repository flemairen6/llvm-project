# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: macu r8, r17, e5, e7
# CHECK: [0xe8,0x8f,0xee,0x53]
macu r8, r17, e5, e7
