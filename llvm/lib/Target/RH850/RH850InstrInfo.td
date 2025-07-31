//===-- RH850InstrInfo.td - Target Description for RH850 Target ----------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// TableGen definitions of RH850 instructions.
//
//===----------------------------------------------------------------------===//

include "RH850InstrFormats.td"

defm Add : BinaryRegRegOrImmOp<"add", 0b001110, 0b010010>;
def And : BinaryRegRegOp<"and", 0b001010>;
def Or : BinaryRegRegOp<"or", 0b001000>;
def Xor : BinaryRegRegOp<"xor", 0b001001>;
