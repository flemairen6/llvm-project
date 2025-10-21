# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK:   ld.bu 390, r8, r22
# CHECK:   encoding: [0x88,0xb7,0x87,0x01]
ld.bu 390, r8, r22

# CHECK:   ld.bu.l 1818452, r16, r22
# CHECK:   encoding: [0xb0,0x07,0x45,0xb5,0x7e,0x37]
ld.bu.l 1818452, r16, r22

# CHECK:   ld.bu [r18]-, r21
# CHECK:   encoding: [0xf2,0x2f,0x70,0xab]
ld.bu [r18]-, r21

# CHECK:   ld.bu [r18]+, r21
# CHECK:   encoding: [0xf2,0x1f,0x70,0xab]
ld.bu [r18]+, r21
