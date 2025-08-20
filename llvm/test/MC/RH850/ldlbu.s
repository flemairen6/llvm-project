# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK:   ldl.bu [r16], r22
# CHECK:   encoding: [0xf0,0x0f,0x70,0xb3]
ldl.bu [r16], r22
