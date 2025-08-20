# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

#CHECK: movea -21026, r17, r21
#CHECK: [0x31,0xae,0xde,0xad]
movea -21026, r17, r21
