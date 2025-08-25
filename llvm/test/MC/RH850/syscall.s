# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: syscall 42
# CHECK: [0xea,0xd7,0x60,0x09]
syscall 42
