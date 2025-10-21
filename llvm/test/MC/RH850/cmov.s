# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# SR Mask : 0

# CHECK: 	cmovv r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x20,0xe3]
cmovv r0, r17, r28

# SR Mask : 1

# CHECK: 	cmovc r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x22,0xe3]
cmovc r0, r17, r28

# CHECK: 	cmovc r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x22,0xe3]
cmovl r0, r17, r28

# SR Mask : 2

# CHECK: 	cmovz r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x24,0xe3]
cmovz r0, r17, r28

# SR Mask : 3

# CHECK: 	cmovnh r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x26,0xe3]
cmovnh r0, r17, r28

# SR Mask : 4

# CHECK: 	cmovn r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x28,0xe3]
cmovn r0, r17, r28

# CHECK: 	cmovn r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x28,0xe3]
cmovs r0, r17, r28

# SR Mask : 5

# CHECK: 	cmovt r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x2a,0xe3]
cmovt r0, r17, r28

# SR Mask : 6

# CHECK: 	cmovlt r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x2c,0xe3]
cmovlt r0, r17, r28

# SR Mask : 7

# CHECK: 	cmovle r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x2e,0xe3]
cmovle r0, r17, r28

# SR Mask : 8

# CHECK: 	cmovnv r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x30,0xe3]
cmovnv r0, r17, r28

# SR Mask : 9

# CHECK: 	cmovnc r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x32,0xe3]
cmovnc r0, r17, r28

# CHECK: 	cmovnc r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x32,0xe3]
cmovnl r0, r17, r28

# SR Mask : 0xa

# CHECK: 	cmovnz r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x34,0xe3]
cmovnz r0, r17, r28

# SR Mask : 0xb

# CHECK: 	cmovh r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x36,0xe3]
cmovh r0, r17, r28

# SR Mask : 0xc

# CHECK: 	cmovp r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x38,0xe3]
cmovp r0, r17, r28

# CHECK: 	cmovp r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x38,0xe3]
cmovns r0, r17, r28

# SR Mask : 0xd
# CHECK: 	cmovsa r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x3a,0xe3]
cmovsa r0, r17, r28

# SR Mask : 0xe
# CHECK: 	cmovge r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x3c,0xe3]
cmovge r0, r17, r28

# SR Mask : 0xf
# CHECK: 	cmovgt r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x3e,0xe3]
cmovgt r0, r17, r28

########## Immediate versions ###########

# SR Mask : 0

# CHECK: 	cmovv 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x00,0xe3]
cmovv 14, r17, r28

# SR Mask : 1

# CHECK: 	cmovc 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x02,0xe3]
cmovc 14, r17, r28

# CHECK: 	cmovc 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x02,0xe3]
cmovl 14, r17, r28

# SR Mask : 2

# CHECK: 	cmovz 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x04,0xe3]
cmovz 14, r17, r28

# SR Mask : 3

# CHECK: 	cmovnh 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x06,0xe3]
cmovnh 14, r17, r28

# SR Mask : 4

# CHECK: 	cmovn 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x08,0xe3]
cmovn 14, r17, r28

# CHECK: 	cmovn 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x08,0xe3]
cmovs 14, r17, r28

# SR Mask : 5

# CHECK: 	cmovt 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x0a,0xe3]
cmovt 14, r17, r28

# SR Mask : 6

# CHECK: 	cmovlt 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x0c,0xe3]
cmovlt 14, r17, r28

# SR Mask : 7

# CHECK: 	cmovle 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x0e,0xe3]
cmovle 14, r17, r28

# SR Mask : 8

# CHECK: 	cmovnv 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x10,0xe3]
cmovnv 14, r17, r28

# SR Mask : 9

# CHECK: 	cmovnc 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x12,0xe3]
cmovnc 14, r17, r28

# CHECK: 	cmovnc 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x12,0xe3]
cmovnl 14, r17, r28

# SR Mask : 0xa

# CHECK: 	cmovnz 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x14,0xe3]
cmovnz 14, r17, r28

# SR Mask : 0xb

# CHECK: 	cmovh 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x16,0xe3]
cmovh 14, r17, r28

# SR Mask : 0xc

# CHECK: 	cmovp 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x18,0xe3]
cmovp 14, r17, r28

# CHECK: 	cmovp 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x18,0xe3]
cmovns 14, r17, r28

# SR Mask : 0xd
# CHECK: 	cmovsa r0, r17, r28
# CHECK:    encoding: [0xe0,0x8f,0x3a,0xe3]
cmovsa r0, r17, r28

# SR Mask : 0xe
# CHECK: 	cmovge 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x1c,0xe3]
cmovge 14, r17, r28

# SR Mask : 0xf
# CHECK: 	cmovgt 14, r17, r28
# CHECK:    encoding: [0xee,0x8f,0x1e,0xe3]
cmovgt 14, r17, r28
