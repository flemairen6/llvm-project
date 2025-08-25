# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: fetrap 13
# CHECK: encoding: [0x40,0x68]
fetrap 13
