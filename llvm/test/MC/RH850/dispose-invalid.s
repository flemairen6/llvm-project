# RUN: not llvm-mc -triple=rh850 -show-encoding %s 2>&1 \
# RUN:        | FileCheck %s --check-prefixes=CHECK-ERROR


# CHECK-ERROR: expecting valid disposable register id
dispose 0, r8
