# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

### 9 bits offset

#CHECK: bins r8, 17, 9, r14
# LSB: 17, MSB: 25, State encoding : 0
#CHECK: [0xe8,0x77,0x92,0x90]
bins r8, 17, 9, r14

#CHECK: bins r8, 15, 9, r14
# LSB: 17, MSB: 25, State encoding : 01
#CHECK: [0xe8,0x77,0xbe,0x78]
bins r8, 15, 9, r14

#CHECK: bins r8, 3, 6, r14
# LSB: 17, MSB: 25, State encoding : 10
#CHECK: [0xe8,0x77,0xd6,0x80]
bins r8, 3, 6, r14
