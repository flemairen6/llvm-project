# RUN: not llvm-mc -triple=rh850 -show-encoding %s 2>&1 \
# RUN:        | FileCheck %s --check-prefixes=CHECK-ERROR

# CHECK-ERROR: expecting even value
bv.9 35
