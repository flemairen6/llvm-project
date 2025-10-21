# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: feret
# CHECK: [0xe0,0x07,0x4a,0x01]
feret
