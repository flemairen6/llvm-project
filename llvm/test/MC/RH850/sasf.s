# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# SR Mask : 0

# CHECK: sasfv r17
# CHECK:  encoding: [0xe0,0x8f,0x00,0x02]
sasfv r17

# SR Mask : 1

# CHECK: sasfc r17
# CHECK: encoding: [0xe1,0x8f,0x00,0x02]
sasfc r17

# CHECK: sasfc r12
# CHECK: encoding: [0xe1,0x67,0x00,0x02]
sasfl r12

# SR Mask : 2

# CHECK: sasfz r12
# CHECK: encoding: [0xe2,0x67,0x00,0x02]
sasfz r12

# SR Mask : 3

# CHECK: sasfnh r12
# CHECK: encoding: [0xe3,0x67,0x00,0x02]
sasfnh r12

# SR Mask : 4

# CHECK: sasfn r12
# CHECK: encoding: [0xe4,0x67,0x00,0x02]
sasfn r12

# CHECK: sasfn r12
# CHECK: encoding: [0xe4,0x67,0x00,0x02]
sasfs r12

# SR Mask : 5

# CHECK: sasft r12
# CHECK: encoding: [0xe5,0x67,0x00,0x02]
sasft r12

# SR Mask : 6

# CHECK: sasflt r12
# CHECK: encoding: [0xe6,0x67,0x00,0x02]
sasflt r12

# SR Mask : 7

# CHECK: sasfle r12
# CHECK: encoding: [0xe7,0x67,0x00,0x02]
sasfle r12

# SR Mask : 8

# CHECK: sasfnv r12
# CHECK: encoding: [0xe8,0x67,0x00,0x02]
sasfnv r12

# SR Mask : 9

# CHECK: sasfnc r12
# CHECK: encoding: [0xe9,0x67,0x00,0x02]
sasfnc r12

# CHECK: sasfnc r12
# CHECK: encoding: [0xe9,0x67,0x00,0x02]
sasfnl r12

# SR Mask : 0xa

# CHECK: sasfnz r12
# CHECK: encoding: [0xea,0x67,0x00,0x02]
sasfnz r12

# SR Mask : 0xb

# CHECK: sasfh r12
# CHECK: encoding: [0xeb,0x67,0x00,0x02]
sasfh r12

# SR Mask : 0xc

# CHECK: sasfp r12
# CHECK: encoding: [0xec,0x67,0x00,0x02]
sasfp r12

# CHECK: sasfp r12
# CHECK: encoding: [0xec,0x67,0x00,0x02]
sasfns r12

# SR Mask : 0xd
# CHECK: encoding: [0xed,0x67,0x00,0x02]
sasfsa r12

# SR Mask : 0xe
# CHECK: sasfge r12
# CHECK: encoding: [0xee,0x67,0x00,0x02]
sasfge r12

# SR Mask : 0xf
# CHECK: sasfgt r12
# CHECK: encoding: [0xef,0x67,0x00,0x02]
sasfgt r12
