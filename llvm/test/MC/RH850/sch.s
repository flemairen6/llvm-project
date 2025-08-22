# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s


# CHECK: sch0r r19, r27
# CHECK: [0xe0,0x9f,0x60,0xdb]
sch0r r19, r27

# CHECK: sch0l r19, r27
# CHECK: [0xe0,0x9f,0x64,0xdb]
sch0l r19, r27

# CHECK: sch1r r19, r27
# CHECK: [0xe0,0x9f,0x62,0xdb]
sch1r r19, r27

# CHECK: sch1l r19, r27
# CHECK: [0xe0,0x9f,0x66,0xdb]
sch1l r19, r27
