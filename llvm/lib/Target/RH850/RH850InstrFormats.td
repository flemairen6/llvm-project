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


let OperandType = "OPERAND_IMMEDIATE" in {
def i32_5bitsImmediate : Operand<i32> {
  // Immediate is stored on 5 bits
  let MCOperandPredicate = [{
    int64_t value = getImm();
    return (value >= -16) && (value < 16);
  }];
}
}

class RegRegInstr : RH850Instruction {
  bits<16> Inst;
  bits<6> opCode;
  bits<5> reg1;
  bits<5> reg0;
  let Inst{15-11} = reg1;
  let Inst{10-5} = opCode;
  let Inst{4-0} = reg0;
}

class ImmRegInstr : RH850Instruction {
  bits<16> Inst;
  bits<6> opCode;
  bits<5> reg;
  bits<5> imm;
  let Inst{15-11} = reg;
  let Inst{10-5} = opCode;
  let Inst{4-0} = imm;
}

class BinaryRegRegOp<string mnemonic, bits<6> opCodeBits> : RegRegInstr {
  let OutOperandList = (outs I32: $dst);
  let InOperandList = (ins I32:$src0, I32:$src1);
  let AsmString = !strconcat(mnemonic, " $src0, $src1");
  bits<5> src0;
  bits<5> src1;
  let reg1 = src1;
  let reg0 = src0;
  let opCode = opCodeBits;
  let Constraints = "$dst = $src1";
}

class BinaryRegImmOp<string mnemonic, bits<6> opCodeBits> : ImmRegInstr {
  let OutOperandList = (outs I32: $dst);
  let InOperandList = (ins i32_5bitsImmediate:$srcImm, I32:$srcReg);
  let AsmString = !strconcat(mnemonic, " $srcImm, $srcReg");
  bits<5> srcImm;
  bits<5> srcReg;
  let reg = srcReg;
  let imm = srcImm;
  let opCode = opCodeBits;
  let Constraints = "$dst = $srcReg";
}

multiclass BinaryRegRegOrImmOp<string mnemonic, bits<6> fromRegOpCode, bits<6> fromImmOpCode> {
  def RegReg : BinaryRegRegOp<mnemonic, fromRegOpCode>;
  def RegImm : BinaryRegImmOp<mnemonic, fromImmOpCode>;
}
