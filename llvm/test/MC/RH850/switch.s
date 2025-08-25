# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: switch r19
# CHECK: [0x53,0x00]
switch r19
