# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK:   ldl.hu [r16], r22
# CHECK:   encoding: [0xf0,0x0f,0x74,0xb3]
ldl.hu [r16], r22
