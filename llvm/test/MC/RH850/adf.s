# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# SR Mask : 0

# CHECK: adfv r0, r17, r28
# CHECK: [0xe0,0x8f,0xa0,0xe3]
adfv r0, r17, r28

# SR Mask : 1

# CHECK: adfc r0, r17, r28
# CHECK: [0xe0,0x8f,0xa2,0xe3]
adfc r0, r17, r28

# CHECK: adfc r0, r17, r28
# CHECK: [0xe0,0x8f,0xa2,0xe3]
adfl r0, r17, r28

# SR Mask : 2

# CHECK: adfz r0, r17, r28
# CHECK: [0xe0,0x8f,0xa4,0xe3]
adfz r0, r17, r28

# SR Mask : 3

# CHECK: adfnh r0, r17, r28
# CHECK: [0xe0,0x8f,0xa6,0xe3]
adfnh r0, r17, r28

# SR Mask : 4

# CHECK: adfn r0, r17, r28
# CHECK: [0xe0,0x8f,0xa8,0xe3]
adfn r0, r17, r28

# CHECK: adfn r0, r17, r28
# CHECK: [0xe0,0x8f,0xa8,0xe3]
adfs r0, r17, r28

# SR Mask : 5

# CHECK: adft r0, r17, r28
# CHECK: [0xe0,0x8f,0xaa,0xe3]
adft r0, r17, r28

# SR Mask : 6

# CHECK: adflt r0, r17, r28
# CHECK: [0xe0,0x8f,0xac,0xe3]
adflt r0, r17, r28

# SR Mask : 7

# CHECK: adfle r0, r17, r28
# CHECK: [0xe0,0x8f,0xae,0xe3]
adfle r0, r17, r28

# SR Mask : 8

# CHECK: adfnv r0, r17, r28
# CHECK: [0xe0,0x8f,0xb0,0xe3]
adfnv r0, r17, r28

# SR Mask : 9

# CHECK: adfnc r0, r17, r28
# CHECK: [0xe0,0x8f,0xb2,0xe3]
adfnc r0, r17, r28

# CHECK: adfnc r0, r17, r28
# CHECK: [0xe0,0x8f,0xb2,0xe3]
adfnl r0, r17, r28

# SR Mask : 0xa

# CHECK: adfnz r0, r17, r28
# CHECK: [0xe0,0x8f,0xb4,0xe3]
adfnz r0, r17, r28

# SR Mask : 0xb

# CHECK: adfh r0, r17, r28
# CHECK: [0xe0,0x8f,0xb6,0xe3]
adfh r0, r17, r28

# SR Mask : 0xc

# CHECK: adfp r0, r17, r28
# CHECK: [0xe0,0x8f,0xb8,0xe3]
adfp r0, r17, r28

# CHECK: adfp r0, r17, r28
# CHECK: [0xe0,0x8f,0xb8,0xe3]
adfns r0, r17, r28

# SR Mask : 0xd is not valid inst

# SR Mask : 0xe
# CHECK: adfge r0, r17, r28
# CHECK: [0xe0,0x8f,0xbc,0xe3]
adfge r0, r17, r28

# SR Mask : 0xf
# CHECK: adfgt r0, r17, r28
# CHECK: [0xe0,0x8f,0xbe,0xe3]
adfgt r0, r17, r28
