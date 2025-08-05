# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# SR Mask : 0

# CHECK: sbfv r0, r17, r28
# CHECK: [0x80,0xe3,0xe0,0x8f]
sbfv r0, r17, r28

# SR Mask : 1

# CHECK: sbfc r0, r17, r28
# CHECK: [0x82,0xe3,0xe0,0x8f]
sbfc r0, r17, r28

# CHECK: sbfc r0, r17, r28
# CHECK: [0x82,0xe3,0xe0,0x8f]
sbfl r0, r17, r28

# SR Mask : 2

# CHECK: sbfz r0, r17, r28
# CHECK: [0x84,0xe3,0xe0,0x8f]
sbfz r0, r17, r28

# SR Mask : 3

# CHECK: sbfnh r0, r17, r28
# CHECK: [0x86,0xe3,0xe0,0x8f]
sbfnh r0, r17, r28

# SR Mask : 4

# CHECK: sbfs r0, r17, r28
# CHECK: [0x88,0xe3,0xe0,0x8f]
sbfs r0, r17, r28

# CHECK: sbfs r0, r17, r28
# CHECK: [0x88,0xe3,0xe0,0x8f]
sbfn r0, r17, r28

# SR Mask : 5

# CHECK: sbft r0, r17, r28
# CHECK: [0x8a,0xe3,0xe0,0x8f]
sbft r0, r17, r28

# SR Mask : 6

# CHECK: sbflt r0, r17, r28
# CHECK: [0x8c,0xe3,0xe0,0x8f]
sbflt r0, r17, r28

# SR Mask : 7

# CHECK: sbfle r0, r17, r28
# CHECK: [0x8e,0xe3,0xe0,0x8f]
sbfle r0, r17, r28

# SR Mask : 8

# CHECK: sbfnv r0, r17, r28
# CHECK: [0x90,0xe3,0xe0,0x8f]
sbfnv r0, r17, r28

# SR Mask : 9

# CHECK: sbfnc r0, r17, r28
# CHECK: [0x92,0xe3,0xe0,0x8f]
sbfnc r0, r17, r28

# CHECK: sbfnc r0, r17, r28
# CHECK: [0x92,0xe3,0xe0,0x8f]
sbfnl r0, r17, r28

# SR Mask : 0xa

# CHECK: sbfnz r0, r17, r28
# CHECK: [0x94,0xe3,0xe0,0x8f]
sbfnz r0, r17, r28

# SR Mask : 0xb

# CHECK: sbfh r0, r17, r28
# CHECK: [0x96,0xe3,0xe0,0x8f]
sbfh r0, r17, r28

# SR Mask : 0xc

# CHECK: sbfns r0, r17, r28
# CHECK: [0x98,0xe3,0xe0,0x8f]
sbfns r0, r17, r28

# CHECK: sbfns r0, r17, r28
# CHECK: [0x98,0xe3,0xe0,0x8f]
sbfp r0, r17, r28

# SR Mask : 0xd is not valid inst

# SR Mask : 0xe
# CHECK: sbfge r0, r17, r28
# CHECK: [0x9c,0xe3,0xe0,0x8f]
sbfge r0, r17, r28

# SR Mask : 0xf
# CHECK: sbfgt r0, r17, r28
# CHECK: [0x9e,0xe3,0xe0,0x8f]
sbfgt r0, r17, r28
