# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK:   ld.hu 390, r8, r22
# CHECK:   encoding: [0xe8,0xb7,0x86,0x01]
ld.hu 390, r8, r22

# CHECK:   ld.hu.l 1818451, r16, r22
# CHECK:   encoding: [0xb0,0x07,0x27,0xb5,0x7e,0x37]
ld.hu.l 1818451, r16, r22

# CHECK:   ld.hu [r18]-, r21
# CHECK:   encoding: [0xf2,0x27,0x74,0xab]
ld.hu [r18]-, r21

# CHECK:   ld.hu [r18]+, r21
# CHECK:   encoding: [0xf2,0x17,0x74,0xab]
ld.hu [r18]+, r21
