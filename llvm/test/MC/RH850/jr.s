# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: jr.l 523431342
# CHECK: encoding: [0xe0,0x02,0xae,0xed,0x32,0x1f]
jr.l 523431342

# CHECK: jr 120410
# CHECK: encoding: [0x81,0x07,0x5a,0xd6]
jr 120410
