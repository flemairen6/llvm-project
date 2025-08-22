# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# SR Mask : 0

# CHECK: setfv r17
# CHECK:  encoding: [0xe0,0x8f,0x00,0x00]
setfv r17

# SR Mask : 1

# CHECK: setfc r17
# CHECK: encoding: [0xe1,0x8f,0x00,0x00]
setfc r17

# SR Mask : 2

# CHECK: setfz r12
# CHECK: encoding: [0xe2,0x67,0x00,0x00]
setfz r12

# SR Mask : 3

# CHECK: setfnh r12
# CHECK: encoding: [0xe3,0x67,0x00,0x00]
setfnh r12

# SR Mask : 4

# CHECK: setfn r12
# CHECK: encoding: [0xe4,0x67,0x00,0x00]
setfn r12

# CHECK: setfn r12
# CHECK: encoding: [0xe4,0x67,0x00,0x00]
setfs r12

# SR Mask : 5

# CHECK: setft r12
# CHECK: encoding: [0xe5,0x67,0x00,0x00]
setft r12

# SR Mask : 6

# CHECK: setflt r12
# CHECK: encoding: [0xe6,0x67,0x00,0x00]
setflt r12

# SR Mask : 7

# CHECK: setfle r12
# CHECK: encoding: [0xe7,0x67,0x00,0x00]
setfle r12

# SR Mask : 8

# CHECK: setfnv r12
# CHECK: encoding: [0xe8,0x67,0x00,0x00]
setfnv r12

# SR Mask : 9

# CHECK: setfnc r12
# CHECK: encoding: [0xe9,0x67,0x00,0x00]
setfnc r12

# CHECK: setfnc r12
# CHECK: encoding: [0xe9,0x67,0x00,0x00]
setfnl r12

# SR Mask : 0xa

# CHECK: setfnz r12
# CHECK: encoding: [0xea,0x67,0x00,0x00]
setfnz r12

# SR Mask : 0xb

# CHECK: setfh r12
# CHECK: encoding: [0xeb,0x67,0x00,0x00]
setfh r12

# SR Mask : 0xc

# CHECK: setfp r12
# CHECK: encoding: [0xec,0x67,0x00,0x00]
setfp r12

# CHECK: setfp r12
# CHECK: encoding: [0xec,0x67,0x00,0x00]
setfns r12

# SR Mask : 0xd
# CHECK: encoding: [0xed,0x67,0x00,0x00]
setfsa r12

# SR Mask : 0xe
# CHECK: setfge r12
# CHECK: encoding: [0xee,0x67,0x00,0x00]
setfge r12

# SR Mask : 0xf
# CHECK: setfgt r12
# CHECK: encoding: [0xef,0x67,0x00,0x00]
setfgt r12
