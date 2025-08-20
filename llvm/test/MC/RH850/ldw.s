# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK:   ld.w 390, r8, r22
# CHECK:   encoding: [0x28,0xb7,0x86,0x01]
ld.w 390, r8, r22

# CHECK:   ld.w.l 1818451, r16, r22
# CHECK:   encoding: [0x90,0x07,0x29,0xb5,0x7e,0x37]
ld.w.l 1818451, r16, r22

# CHECK:   ld.w [r18]-, r21
# CHECK:   encoding: [0xf2,0x27,0x78,0xab]
ld.w [r18]-, r21

# CHECK:   ld.w [r18]+, r21
# CHECK:   encoding: [0xf2,0x17,0x78,0xab]
ld.w [r18]+, r21
