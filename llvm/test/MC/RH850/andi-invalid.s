# RUN: not llvm-mc -triple=rh850 -show-encoding %s 2>&1 \
# RUN:        | FileCheck %s --check-prefixes=CHECK-ERROR

# CHECK-ERROR: expecting positive value
andi -2, r14, r26
