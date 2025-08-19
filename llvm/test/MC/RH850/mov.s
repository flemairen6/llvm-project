# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

#CHECK: mov r8, r12
#CHECK: [0x08,0x60]
mov r8, r12

#CHECK: mov 14, r12
#CHECK: [0x0e,0x62]
mov 14, r12

#CHECK: mov.l 1588444911, r14
#CHECK: [0x2e,0x06,0xef,0xbe,0xad,0x5e]
mov.l 0x5eadbeef, r14
