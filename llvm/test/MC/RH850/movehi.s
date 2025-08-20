# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

#CHECK: movhi -21026, r17, r21
#CHECK: [0x51,0xae,0xde,0xad]
movhi -21026, r17, r21
