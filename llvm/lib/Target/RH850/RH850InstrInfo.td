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

// FIXME: This is a dummy instruction just to get the backend building, stolen
// from the SPIR-V backend. Delete it and replace it with something real.
class SimpleOp<string name, bits<16> opCode>: Op<opCode, (outs), (ins), name>;
def OpNop: SimpleOp<"OpNop", 0>;
