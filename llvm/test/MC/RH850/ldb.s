# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK:   ld.b 390, r8, r22
# CHECK:   encoding: [0x08,0xb7,0x86,0x01]
ld.b 390, r8, r22

# CHECK:   ld.b.l 1818451, r16, r22
# CHECK:   encoding: [0x90,0x07,0x35,0xb5,0x7e,0x37]
ld.b.l 1818451, r16, r22

# CHECK:   ld.b [r18]-, r21
# CHECK:   encoding: [0xf2,0x27,0x70,0xab]
ld.b [r18]-, r21

# CHECK:   ld.b [r18]+, r21
# CHECK:   encoding: [0xf2,0x17,0x70,0xab]
ld.b [r18]+, r21
