# RUN: llvm-mc -triple=rh850 -show-encoding %s \
# RUN:        | FileCheck %s

# CHECK: encoding: [0xb5,0x07,0x6f,0x95,0xfe,0x02]
st.dw r18, 98134, r21
