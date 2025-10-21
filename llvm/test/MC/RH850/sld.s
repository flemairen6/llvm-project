# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: sld.b 98, r12
# CHECK: encoding: [0x62,0x63]
sld.b 98, r12

# CHECK: sld.bu 11, r14
# CHECK: encoding: [0x6b,0x70]
sld.bu 11, r14

# CHECK: sld.h 77, r21
# CHECK: encoding: [0x4d,0xac]
sld.h 77, r21

# CHECK: sld.hu 8, r7
# CHECK: encoding: [0x78,0x38]
sld.hu 8, r7

# CHECK: sld.w 60, r26
# CHECK: encoding: [0x1e,0xd5]
sld.w 60, r26
