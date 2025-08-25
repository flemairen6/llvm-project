# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: tst r21, r9
# CHECK: [0x75,0x49]
tst r21, r9
