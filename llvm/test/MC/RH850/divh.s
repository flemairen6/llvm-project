# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: divh r11, r22
# CHECK: [0x4b,0xb0]
divh r11, r22

# CHECK: divh r14, r17, r19
# CHECK: [0x80,0x9a,0xf1,0x77]
divh r14, r17, r19
