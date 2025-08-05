# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: eiret
# CHECK: [0x48,0x01,0xe0,0x07]
eiret
