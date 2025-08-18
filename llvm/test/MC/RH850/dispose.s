# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: dispose 0, r26, r29, r31
# CHECK: [0x40,0x06,0x60,0x20]
dispose 0, r26, r29, r31


# CHECK: dispose 0, r26, r29, r31
# CHECK: [0x40,0x06,0x60,0x20]
dispose 0, 0x103

# CHECK: dispose 0, r26, r29, r31, [r7]
# CHECK: [0x40,0x06,0x67,0x20]
dispose 0, r26, r29, r31, [r7]

# CHECK: dispose 0, r26, r29, r31, [r7]
# CHECK: [0x40,0x06,0x67,0x20]
dispose 0, 0x103, [r7]
