# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: synce
# CHECK: [0x1d,0x00]
synce
