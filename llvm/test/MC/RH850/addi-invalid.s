# RUN: not llvm-mc -triple=rh850 -show-encoding %s 2>&1 \
# RUN:        | FileCheck %s --check-prefixes=CHECK-ERROR

# CHECK-ERROR: integer value doesn't fit on 16 bits
addi 32768, r14, r26
