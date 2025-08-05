# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: synci
# CHECK: [0x1c,0x00]
synci
