# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK:   ldl.w [r16], r22
# CHECK:   encoding: [0xf0,0x07,0x78,0xb3]
ldl.w [r16], r22
