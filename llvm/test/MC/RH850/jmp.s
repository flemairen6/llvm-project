# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: jmp 123456, [r22]
# CHECK: encoding: [0xf6,0x06,0x40,0xe2,0x01,0x00]
jmp 123456, [r22]

# CHECK: jmp [r18]
# CHECK: encoding: [0x72,0x00]
jmp [r18]
