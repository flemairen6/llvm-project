# RUN: not llvm-mc -triple=rh850 -show-encoding %s 2>&1 \
# RUN:        | FileCheck %s --check-prefixes=CHECK-ERROR

# CHECK-ERROR: value should fit on 5 bits
add 18, r14

# CHECK-ERROR: expecting integer value
add --19, r12
