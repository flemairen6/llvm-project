//===-- RH850InstrFormats.td - RH850 Instruction format --*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

class RH850Instruction : Instruction {
  let Namespace = "RH850";
  let DecoderNamespace = "RH850";
}

// TODO: Constrain the fact that dst should be equal to src1
class BitwiseLogicOp<string mnemonic, bits<6> encoding> : RH850Instruction {
  let OutOperandList = (outs I32: $dst);
  let InOperandList = (ins I32:$src0, I32:$src1);
  let AsmString = !strconcat(mnemonic, " $src0, $src1");
  bits<16> Inst;
  bits<5> src0;
  bits<5> src1;
  let Inst{15-11} = src1;
  let Inst{10-5} = encoding;
  let Inst{4-0} = src0;
}
