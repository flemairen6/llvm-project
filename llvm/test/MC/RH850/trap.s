# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: trap 17
# CHECK: [0xf1,0x07,0x00,0x01]
trap 17
