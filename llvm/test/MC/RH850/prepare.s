# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: prepare r26, r29, r31, 0
# CHECK: [0x80,0x07,0x61,0x20]
prepare r26, r29, r31, 0

# CHECK: prepare.sp r26, r29, r31, 0
# CHECK: [0x80,0x07,0x63,0x20]
prepare.sp r26, r29, r31, 0

# CHECK: prepare.lo r26, r29, r31, 0, -1
# CHECK: [0x80,0x07,0x6b,0x20,0xff,0xff]
prepare.lo r26, r29, r31, 0, -1

# CHECK: prepare.hi r26, r29, r31, 0, 61374
# CHECK: [0x80,0x07,0x73,0x20,0xbe,0xef]
prepare.hi r26, r29, r31, 0, 0xefbe

# CHECK: prepare.dw r26, r29, r31, 0, 4022250974
# CHECK: [0x80,0x07,0x7b,0x20,0xde,0xad,0xbe,0xef]
prepare.dw r26, r29, r31, 0, 0xefbeadde
