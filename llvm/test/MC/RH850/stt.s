# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: stt.b 98, r12
# CHECK: encoding: [0xe2,0x63]
stt.b 98, r12

# CHECK: stt.h 77, r21
# CHECK: encoding: [0xcd,0xac]
stt.h 77, r21

# CHECK: stt.w 60, r26
# CHECK: encoding: [0x1f,0xd5]
stt.w 60, r26
