# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: syncm
# CHECK: [0x1e,0x00]
syncm
