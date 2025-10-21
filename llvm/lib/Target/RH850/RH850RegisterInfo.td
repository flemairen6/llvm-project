//===--- RH850RegisterInfo.td - RH850 Register defs --------*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// TableGen definitions of the RH850 register file.
//
//===----------------------------------------------------------------------===//

let Namespace = "RH850" in {

class RH850GPRegister<bits<5> ID, list<string> alt = []> : Register<"r" #ID> {
  let HWEncoding{4-0} = ID;
  let AltNames = alt;
}

def SR : Register<"SR">;

// Comments are verbatim from Renesas doc

// r0 Zero register Always retains 0
def R0 : RH850GPRegister<0, ["zero"]> {
  let isConstant = true;
}

// r1 Assembler reserved register Used as working register for generating addresses
def R1 : RH850GPRegister<1>;

// r2 Register for address and data variables (used when the real-time OS
// used does not use this register)
def R2 : RH850GPRegister<2, ["hp"]>;

// r3 Stack pointer (SP) Used for generating a stack frame when a function is called
def R3 : RH850GPRegister<3, ["sp"]>;

// r4 Global pointer (GP) Used for accessing a global variable in the data area
def R4 : RH850GPRegister<4, ["gp"]>;

// r5 Text pointer (TP) Used as a register that indicates the start of the text area
// (area where program code is placed)
def R5 : RH850GPRegister<5, ["tp"]>;

// r6 to r29 Register for addresses and data variables
// r6 to r19 are caller save registers
def R6 : RH850GPRegister<6>;
def R7 : RH850GPRegister<7>;
def R8 : RH850GPRegister<8>;
def R9 : RH850GPRegister<9>;
def R10 : RH850GPRegister<10>;
def R11 : RH850GPRegister<11>;
def R12 : RH850GPRegister<12>;
def R13 : RH850GPRegister<13>;
def R14 : RH850GPRegister<14>;
def R15 : RH850GPRegister<15>;
def R16 : RH850GPRegister<16>;
def R17 : RH850GPRegister<17>;
def R18 : RH850GPRegister<18>;
def R19 : RH850GPRegister<19>;

// r20 to r31 are callee save register
def R20 : RH850GPRegister<20>;
def R21 : RH850GPRegister<21>;
def R22 : RH850GPRegister<22>;
def R23 : RH850GPRegister<23>;
def R24 : RH850GPRegister<24>;
def R25 : RH850GPRegister<25>;
def R26 : RH850GPRegister<26>;
def R27 : RH850GPRegister<27>;
def R28 : RH850GPRegister<28>;
def R29 : RH850GPRegister<29>;

// r30 Element pointer (EP) Used as a base pointer for generating addresses when accessing memory
def R30 : RH850GPRegister<30, ["ep"]>;

// r31 Link pointer (LP) Used when the compiler calls a function
def R31 : RH850GPRegister<31, ["lp"]>;

def sub32_low: SubRegIndex<32>;
def sub32_high: SubRegIndex<32, 32>;

class ExtRegister<bits<4> ID, list<Register> subRegs> : Register<"e" #ID> {
  let HWEncoding{3-0} = ID;
  let SubRegIndices = [sub32_high, sub32_low];
  let SubRegs = subRegs;
  let CoveredBySubRegs = true;
}

def E1 : ExtRegister<1, [R2, R3]>;
def E2 : ExtRegister<2, [R4, R5]>;
def E3 : ExtRegister<3, [R6, R7]>;
def E4 : ExtRegister<4, [R8, R9]>;
def E5 : ExtRegister<5, [R10, R11]>;
def E6 : ExtRegister<6, [R12, R13]>;
def E7 : ExtRegister<7, [R14, R15]>;
def E8 : ExtRegister<8, [R16, R17]>;
def E9 : ExtRegister<9, [R18, R19]>;
def E10 : ExtRegister<10, [R20, R21]>;
def E11 : ExtRegister<11, [R22, R23]>;
def E12 : ExtRegister<12, [R24, R25]>;
def E13 : ExtRegister<13, [R26, R27]>;
def E14 : ExtRegister<14, [R28, R29]>;
def E15 : ExtRegister<15, [R30, R31]>;

def I32 : RegisterClass<"RH850", [i32], 32, (add
  R0, R3, R6, R7, R8, R9, R10, R11, R12, R13, R14, R15,
  R16, R17, R18, R19, R20, R21, R22, R23, R24, R25,
  R26, R27, R28, R29, R30, R31)>;

// R0 can be used as source but not as destination
def I32Dest : RegisterClass<"RH850", [i32], 32, (add
  R6, R7, R8, R9, R10, R11, R12, R13, R14, R15, R16,
  R17, R18, R19, R20, R21, R22, R23, R24, R25, R26,
  R27, R28, R29, R30, R31)>;

def I64 : RegisterClass<"RH850", [i64], 64, (add
  E1, E2, E3, E4, E5, E6, E7, E8, E9, E10, E11,
  E12, E13, E14, E15)>;

def I64Dest : RegisterClass<"RH850", [i64], 64, (add
  E3, E4, E5, E6, E7, E8, E9, E10, E11, E12,
  E13, E14)>;

def SavableRestorable : RegisterClass<"RH850", [i32], 32, (add
  R20, R21, R22, R23, R24, R25, R26, R27, R28, R29, R30, R31)>;
}
