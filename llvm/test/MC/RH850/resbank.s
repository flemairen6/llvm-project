# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: resbank
# CHECK: [0xe0,0x07,0x60,0x81]
resbank
