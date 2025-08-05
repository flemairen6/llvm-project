# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: snooze
# CHECK: [0x20,0x01,0xe0,0x0f]
snooze
