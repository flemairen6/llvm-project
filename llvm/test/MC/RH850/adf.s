# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# SR Mask : 0

# CHECK: adfv r0, r17, r28
# CHECK: [0xa0,0xe3,0xe0,0x8f]
adfv r0, r17, r28

# SR Mask : 1

# CHECK: adfc r0, r17, r28
# CHECK: [0xa2,0xe3,0xe0,0x8f]
adfc r0, r17, r28

# CHECK: adfc r0, r17, r28
# CHECK: [0xa2,0xe3,0xe0,0x8f]
adfl r0, r17, r28

# SR Mask : 2

# CHECK: adfz r0, r17, r28
# CHECK: [0xa4,0xe3,0xe0,0x8f]
adfz r0, r17, r28

# SR Mask : 3

# CHECK: adfnh r0, r17, r28
# CHECK: [0xa6,0xe3,0xe0,0x8f]
adfnh r0, r17, r28

# SR Mask : 4

# CHECK: adfs r0, r17, r28
# CHECK: [0xa8,0xe3,0xe0,0x8f]
adfs r0, r17, r28

# CHECK: adfs r0, r17, r28
# CHECK: [0xa8,0xe3,0xe0,0x8f]
adfn r0, r17, r28

# SR Mask : 5

# CHECK: adft r0, r17, r28
# CHECK: [0xaa,0xe3,0xe0,0x8f]
adft r0, r17, r28

# SR Mask : 6

# CHECK: adflt r0, r17, r28
# CHECK: [0xac,0xe3,0xe0,0x8f]
adflt r0, r17, r28

# SR Mask : 7

# CHECK: adfle r0, r17, r28
# CHECK: [0xae,0xe3,0xe0,0x8f]
adfle r0, r17, r28

# SR Mask : 8

# CHECK: adfnv r0, r17, r28
# CHECK: [0xb0,0xe3,0xe0,0x8f]
adfnv r0, r17, r28

# SR Mask : 9

# CHECK: adfnc r0, r17, r28
# CHECK: [0xb2,0xe3,0xe0,0x8f]
adfnc r0, r17, r28

# CHECK: adfnc r0, r17, r28
# CHECK: [0xb2,0xe3,0xe0,0x8f]
adfnl r0, r17, r28

# SR Mask : 0xa

# CHECK: adfnz r0, r17, r28
# CHECK: [0xb4,0xe3,0xe0,0x8f]
adfnz r0, r17, r28

# SR Mask : 0xb

# CHECK: adfh r0, r17, r28
# CHECK: [0xb6,0xe3,0xe0,0x8f]
adfh r0, r17, r28

# SR Mask : 0xc

# CHECK: adfns r0, r17, r28
# CHECK: [0xb8,0xe3,0xe0,0x8f]
adfns r0, r17, r28

# CHECK: adfns r0, r17, r28
# CHECK: [0xb8,0xe3,0xe0,0x8f]
adfp r0, r17, r28

# SR Mask : 0xd is not valid inst

# SR Mask : 0xe
# CHECK: adfge r0, r17, r28
# CHECK: [0xbc,0xe3,0xe0,0x8f]
adfge r0, r17, r28

# SR Mask : 0xf
# CHECK: adfgt r0, r17, r28
# CHECK: [0xbe,0xe3,0xe0,0x8f]
adfgt r0, r17, r28
