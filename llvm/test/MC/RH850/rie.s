# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: rie
# CHECK: [0x40,0x00]
rie

# CHECK: rie 12, 7
# CHECK: [0xf7,0x67,0x00,0x00]
rie 12, 7
