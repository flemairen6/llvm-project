# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: jarl.l 200126390, r22
# CHECK: encoding: [0xf6,0x02,0xb6,0xaf,0xed,0x0b]
jarl.l 200126390, r22

# CHECK: jarl 120410, r22
# CHECK: encoding: [0x81,0xb7,0x5a,0xd6]
jarl 120410, r22

# CHECK: jarl [r18], r22
# CHECK: encoding: [0xf2,0xc7,0x60,0xb1]
jarl [r18], r22
