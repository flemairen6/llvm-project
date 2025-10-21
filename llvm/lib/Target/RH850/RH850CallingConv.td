//===-- RH850CallingConv.td - Calling Conventions for RH850 --*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
///
/// \file
/// This describes the calling conventions for the RH850 architectures. These
/// conventions assume Int to be 4 bytes and 4 byte aligned.
///
//===----------------------------------------------------------------------===//

// TODO: Add support for C Calling convention

//===----------------------------------------------------------------------===//
// Return Value Calling Conventions
//===----------------------------------------------------------------------===//

/// This is the root return-value convention for the RH850 backend.
let Entry = 1 in
def RetCC_RH850_Common : CallingConv<[
    CCIfType<[i1,i8,i16,i32], CCAssignToReg<[R10,R11]>>
]>;

//===----------------------------------------------------------------------===//
// RH850 C Calling Convention
//===----------------------------------------------------------------------===//

/// CC_RH850_Common - In all RH850 calling conventions, extra integers, FP
/// values and structs are spilled on the stack.
let Entry = 1 in
def CC_RH850_Common : CallingConv<[
  // Integer values of less than 4 bytes are promoted.
  CCIfType<[i1,i8, i16],  CCPromoteToType<i32>>,
  CCIfType<[i32], CCAssignToReg<[R6,R7,R8,R9]>>,
  CCIfByVal<CCAssignToRegAndStack<[R6,R7,R8,R9], 4, 4>>,
  CCAssignToStack<4, 4>
]>;

//===----------------------------------------------------------------------===//
// Callee-saved Registers.
//===----------------------------------------------------------------------===//

def CSR_NoRegs : CalleeSavedRegs<(add)>;

def CSR_STD : CalleeSavedRegs<(add R20, R21, R22, R23, R24, R25,
                                   R26, R27, R28, R29, R30, R31)>;
