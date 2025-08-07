# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

### 9 bits offset

# CHECK: bv.9 -36
# CHECK: [0xe0,0xed]
bv.9 -36

# CHECK: bc.9 128
# CHECK: [0x81,0x45]
bc.9 128

# CHECK: bc.9 64
# CHECK: [0x81,0x25]
bl.9 64

# CHECK: bz.9 192
# CHECK: [0x82,0x65]
bz.9 192

# CHECK: bnh.9 192
# CHECK: [0x83,0x65]
bnh.9 192

# CHECK: bn.9 192
# CHECK: [0x84,0x65]
bn.9 192

# CHECK: bt 34
# CHECK: [0x95,0x15]
bt 34

# CHECK: bt 36
# CHECK: [0xa5,0x15]
br 36

# CHECK: blt.9 34
# CHECK: [0x96,0x15]
blt.9 34

# CHECK: ble.9 34
# CHECK: [0x97,0x15]
ble.9 34

# CHECK: bnv.9 34
# CHECK: [0x98,0x15]
bnv.9 34

# CHECK: bnc.9 34
# CHECK: [0x99,0x15]
bnc.9 34

# CHECK: bnc.9 36
# CHECK: [0xa9,0x15]
bnl.9 36

# CHECK: bnz.9 36
# CHECK: [0xaa,0x15]
bnz.9 36

# CHECK: bh.9 36
# CHECK: [0xab,0x15]
bh.9 36

# CHECK: bp.9 36
# CHECK: [0xac,0x15]
bp.9 36

# CHECK: bsa.9 36
# CHECK: [0xad,0x15]
bsa.9 36

# CHECK: bge.9 36
# CHECK: [0xae,0x15]
bge.9 36

# CHECK: bgt.9 36
# CHECK: [0xaf,0x15]
bgt.9 36

### 17 bit offset
# CHECK: bv.17 -3176
# CHECK: [0xf0,0x07,0x99,0xf3]
bv.17 -3176

# CHECK: bc.17 48058
# CHECK: [0xe1,0x07,0xbb,0xbb]
bc.17 48058

# CHECK: bc.17 52650
# CHECK: [0xe1,0x07,0xab,0xcd]
bl.17 52650

# CHECK: bz.17 8960
# CHECK: [0xe2,0x07,0x01,0x23]
bz.17 8960

# CHECK: bnh.17 8960
# CHECK: [0xe3,0x07,0x01,0x23]
bnh.17 8960

# CHECK: bn.17 8960
# CHECK: [0xe4,0x07,0x01,0x23]
bn.17 8960

# CHECK: blt.17 8960
# CHECK: [0xe6,0x07,0x01,0x23]
blt.17 8960

# CHECK: ble.17 8960
# CHECK: [0xe7,0x07,0x01,0x23]
ble.17 8960

# CHECK: bnv.17 8960
# CHECK: [0xe8,0x07,0x01,0x23]
bnv.17 8960

# CHECK: bnc.17 8960
# CHECK: [0xe9,0x07,0x01,0x23]
bnc.17 8960

# CHECK: bnc.17 52650
# CHECK: [0xe9,0x07,0xab,0xcd]
bnl.17 52650

# CHECK: bnz.17 52650
# CHECK: [0xea,0x07,0xab,0xcd]
bnz.17 52650

# CHECK: bh.17 52650
# CHECK: [0xeb,0x07,0xab,0xcd]
bh.17 52650

# CHECK: bp.17 52650
# CHECK: [0xec,0x07,0xab,0xcd]
bp.17 52650

# CHECK: bsa.17 52650
# CHECK: [0xed,0x07,0xab,0xcd]
bsa.17 52650

# CHECK: bge.17 52650
# CHECK: [0xee,0x07,0xab,0xcd]
bge.17 52650

# CHECK: bgt.17 52650
# CHECK: [0xef,0x07,0xab,0xcd]
bgt.17 52650
