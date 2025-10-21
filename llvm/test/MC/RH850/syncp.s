# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: syncp
# CHECK: [0x1f,0x00]
syncp
