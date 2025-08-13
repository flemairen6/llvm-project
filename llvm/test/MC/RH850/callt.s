# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: callt 60
# CHECK: [0x3c,0x02]
callt 60
