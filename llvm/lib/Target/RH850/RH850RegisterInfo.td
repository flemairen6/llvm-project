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
// Comments are verbatiom from Renesas doc

// r0 Zero register Always retains 0
def R0 : Register<"%r0">;

// r1 Assembler reserved register Used as working register for generating addresses
def R1 : Register<"%r1">;

// r2 Register for address and data variables (used when the real-time OS
// used does not use this register)
def R2 : Register<"%r2">;

// r3 Stack pointer (SP) Used for generating a stack frame when a function is called
def R3 : Register<"%r3">;

// r4 Global pointer (GP) Used for accessing a global variable in the data area
def R4 : Register<"%r4">;

// r5 Text pointer (TP) Used as a register that indicates the start of the text area
// (area where program code is placed)
def R5 : Register<"%r5">;

// r6 to r29 Register for addresses and data variables
def R6 : Register<"%r6">;
def R7 : Register<"%r7">;
def R8 : Register<"%r8">;
def R9 : Register<"%r9">;
def R10 : Register<"%r10">;
def R11 : Register<"%r11">;
def R12 : Register<"%r12">;
def R13 : Register<"%r13">;
def R14 : Register<"%r14">;
def R15 : Register<"%r15">;
def R16 : Register<"%r16">;
def R17 : Register<"%r17">;
def R18 : Register<"%r18">;
def R19 : Register<"%r19">;
def R20 : Register<"%r20">;
def R21 : Register<"%r21">;
def R22 : Register<"%r22">;
def R23 : Register<"%r23">;
def R24 : Register<"%r24">;
def R25 : Register<"%r25">;
def R26 : Register<"%r26">;
def R27 : Register<"%r27">;
def R28 : Register<"%r28">;
def R29 : Register<"%r29">;

// r30 Element pointer (EP) Used as a base pointer for generating addresses when accessing memory
def R30 : Register<"%r30">;

// r31 Link pointer (LP) Used when the compiler calls a function
def R31 : Register<"%r31">;

def PC : Register<"%pc">;

def I32 : RegisterClass<"RH850", [i32], 32, (add
  R6, R7, R8, R9, R10, R11, R12, R13, R14, R15, R16,
  R17, R18, R19, R20, R21, R22,  R23, R24, R25, R26,
  R27, R28, R29)>;

def I16 : RegisterClass<"RH850", [i16], 16, (add
  R6, R7, R8, R9, R10, R11, R12, R13, R14, R15, R16,
  R17, R18, R19, R20, R21, R22,  R23, R24, R25, R26,
  R27, R28, R29)>;

def I8 : RegisterClass<"RH850", [i8], 8, (add
  R6, R7, R8, R9, R10, R11, R12, R13, R14, R15, R16,
  R17, R18, R19, R20, R21, R22,  R23, R24, R25, R26,
  R27, R28, R29)>;
}
