# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# SR Mask : 0

# CHECK: sbfv r0, r17, r28
# CHECK: [0xe0,0x8f,0x80,0xe3]
sbfv r0, r17, r28

# SR Mask : 1

# CHECK: sbfc r0, r17, r28
# CHECK: [0xe0,0x8f,0x82,0xe3]
sbfc r0, r17, r28

# CHECK: sbfc r0, r17, r28
# CHECK: [0xe0,0x8f,0x82,0xe3]
sbfl r0, r17, r28

# SR Mask : 2

# CHECK: sbfz r0, r17, r28
# CHECK: [0xe0,0x8f,0x84,0xe3]
sbfz r0, r17, r28

# SR Mask : 3

# CHECK: sbfnh r0, r17, r28
# CHECK: [0xe0,0x8f,0x86,0xe3]
sbfnh r0, r17, r28

# SR Mask : 4

# CHECK: sbfn r0, r17, r28
# CHECK: [0xe0,0x8f,0x88,0xe3]
sbfn r0, r17, r28

# CHECK: sbfn r0, r17, r28
# CHECK: [0xe0,0x8f,0x88,0xe3]
sbfs r0, r17, r28

# SR Mask : 5

# CHECK: sbft r0, r17, r28
# CHECK: [0xe0,0x8f,0x8a,0xe3]
sbft r0, r17, r28

# SR Mask : 6

# CHECK: sbflt r0, r17, r28
# CHECK: [0xe0,0x8f,0x8c,0xe3]
sbflt r0, r17, r28

# SR Mask : 7

# CHECK: sbfle r0, r17, r28
# CHECK: [0xe0,0x8f,0x8e,0xe3]
sbfle r0, r17, r28

# SR Mask : 8

# CHECK: sbfnv r0, r17, r28
# CHECK: [0xe0,0x8f,0x90,0xe3]
sbfnv r0, r17, r28

# SR Mask : 9

# CHECK: sbfnc r0, r17, r28
# CHECK: [0xe0,0x8f,0x92,0xe3]
sbfnc r0, r17, r28

# CHECK: sbfnc r0, r17, r28
# CHECK: [0xe0,0x8f,0x92,0xe3]
sbfnl r0, r17, r28

# SR Mask : 0xa

# CHECK: sbfnz r0, r17, r28
# CHECK: [0xe0,0x8f,0x94,0xe3]
sbfnz r0, r17, r28

# SR Mask : 0xb

# CHECK: sbfh r0, r17, r28
# CHECK: [0xe0,0x8f,0x96,0xe3]
sbfh r0, r17, r28

# SR Mask : 0xc

# CHECK: sbfp r0, r17, r28
# CHECK: [0xe0,0x8f,0x98,0xe3]
sbfp r0, r17, r28

# CHECK: sbfp r0, r17, r28
# CHECK: [0xe0,0x8f,0x98,0xe3]
sbfns r0, r17, r28

# SR Mask : 0xd is not valid inst

# SR Mask : 0xe
# CHECK: sbfge r0, r17, r28
# CHECK: [0xe0,0x8f,0x9c,0xe3]
sbfge r0, r17, r28

# SR Mask : 0xf
# CHECK: sbfgt r0, r17, r28
# CHECK: [0xe0,0x8f,0x9e,0xe3]
sbfgt r0, r17, r28
