# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: ei
# CHECK: [0x60,0x01,0xe0,0x87]
ei
