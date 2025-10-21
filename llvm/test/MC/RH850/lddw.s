# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK:   ld.dw 1818452, r16, r22
# CHECK:   encoding: [0xb0,0x07,0x49,0xb5,0x7e,0x37]
ld.dw 1818452, r16, r22
