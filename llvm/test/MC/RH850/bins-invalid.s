# RUN: not llvm-mc -triple=rh850 -show-encoding %s 2>&1 \
# RUN:        | FileCheck %s --check-prefixes=CHECK-ERROR

# CHECK-ERROR: invalid position or width
bins r17, 24, 18, r14
