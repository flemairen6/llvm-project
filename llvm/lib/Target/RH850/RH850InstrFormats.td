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

def Imm5BitsI32 : AsmOperandClass {
  let Name = "Imm5BitsI32";
  let ParserMethod = "tryParseImmXBits32<5, SignSema::Signed>";
  let SuperClasses = [ImmAsmOperand];
}

def Imm16BitsI32S : AsmOperandClass {
  let Name = "Imm16BitsI32Signed";
  let ParserMethod = "tryParseImmXBits32<16, SignSema::Signed>";
  let SuperClasses = [ImmAsmOperand];
}

def Imm16BitsI32U : AsmOperandClass {
  let Name = "Imm16BitsI32Unsigned";
  let ParserMethod = "tryParseImmXBits32<16, SignSema::Unsigned>";
  let SuperClasses = [ImmAsmOperand];
}

let OperandType = "OPERAND_IMMEDIATE" in {
def i32_5bitsImmediate : Operand<i32> {
  let ParserMatchClass = Imm5BitsI32;
}

def i32_16bitsImmediateSigned : Operand<i32> {
  let ParserMatchClass = Imm16BitsI32S;
}

def i32_16bitsImmediateUnsigned : Operand<i32> {
  let ParserMatchClass = Imm16BitsI32U;
}
}

// Format I in the official documentation
class RegRegInstr : RH850Instruction {
  bits<16> Inst;
  bits<6> opCode;
  bits<5> reg1;
  bits<5> reg0;
  let Inst{15-11} = reg1;
  let Inst{10-5} = opCode;
  let Inst{4-0} = reg0;
}

// Format II in the official documentation
class ImmRegInstr : RH850Instruction {
  bits<16> Inst;
  bits<6> opCode;
  bits<5> reg;
  bits<5> imm;
  let Inst{15-11} = reg;
  let Inst{10-5} = opCode;
  let Inst{4-0} = imm;
}

// Format III in the official documentation
class CondBranchInstr : RH850Instruction {
  bits<16> Inst;
  bits<4> opCode;
  bits<5> disp0;
  bits<3> disp1;
  bits<4> cond;
  let Inst{15-11} = disp0;
  let Inst{10-7} = opCode;
  let Inst{6-4} = disp1;
  let Inst{3-0} = cond;
}

// Format IV in the official documentation
class LoadStore16bitsInstr : RH850Instruction {
  bits<16> Inst;
  bits<4> opCode;
  bits<5> reg;
  bits<7> disp;
  bits<1> subOpCode;
  let Inst{15-11} = reg;
  let Inst{10-7} = opCode;
  let Inst{6-0} = disp;
  let disp{0} = subOpCode;
}

// Format IV option 2 in the official documentation
class LoadStoreLongOpCodeInstr : RH850Instruction {
  bits<16> Inst;
  bits<7> opCode;
  bits<5> reg;
  bits<4> disp;
  let Inst{15-11} = reg;
  let Inst{10-4} = opCode;
  let Inst{3-0} = disp;
}

// Format V in the official documentation
class JumpInstr : RH850Instruction {
  bits<32> Inst;
  bits<5> opCode;
  bits<5> reg;
  bits<22> disp;
  let Inst{31-27} = reg;
  let Inst{26-22} = opCode;
  let Inst{21-0} = disp;
}

// Format VI in the official documentation
class ThreeOpInstr : RH850Instruction {
  bits<32> Inst;
  bits<6> opCode;
  bits<5> reg1;
  bits<5> reg0;
  bits<16> imm;
  let Inst{31-27} = reg1;
  let Inst{26-21} = opCode;
  let Inst{20-16} = reg0;
  let Inst{15-0} = imm;
}

// Format VII in the official documentation
class LoadStore32BitsInstr : RH850Instruction {
  bits<32> Inst;
  bits<6> opCode;
  bits<5> reg1;
  bits<5> reg0;
  bits<16> disp;
  bits<1> subOpCode;
  let Inst{31-27} = reg1;
  let Inst{26-21} = opCode;
  let Inst{20-16} = reg0;
  let Inst{15-0} = disp;
  let disp{0} = subOpCode;
}

// Format VIII in the official documentation
class BitManipulationInstr : RH850Instruction {
  bits<32> Inst;
  bits<6> opCode;
  bits<5> reg;
  bits<16> disp;
  bits<2> subOpCode;
  bits<3> bitSpec;
  let Inst{31-30} = subOpCode;
  let Inst{29-27} = bitSpec;
  let Inst{26-21} = opCode;
  let Inst{20-16} = reg;
  let Inst{15-0} = disp;
}

// Format IX in the official documentation
class ExtRegInstr : RH850Instruction {
  bits<32> Inst;
  bits<6> opCode;
  bits<5> reg0;
  bits<5> reg1;
  bits<15> subOpCode;
  let Inst{31-27} = reg1;
  let Inst{26-21} = opCode;
  let Inst{20-16} = reg0;
  let Inst{15-1} = subOpCode;
  let Inst{0} = 0;
}

// Format X in the official documentation
class ExtImmInstr : RH850Instruction {
  bits<32> Inst;
  bits<6> opCode;
  bits<5> subOpCode0;
  bits<5> subOpCode1;
  bits<15> subOpCode2;
  let Inst{31-27} = subOpCode0;
  let Inst{26-21} = opCode;
  let Inst{20-16} = subOpCode1;
  let Inst{15-1} = subOpCode2;
  let Inst{0} = 0;
}


// Format XI in the official documentation
class ThreeRegInstr : RH850Instruction {
  bits<32> Inst;
  bits<6> opCode;
  bits<10> subOpCode;
  bits<5> reg2;
  bits<5> reg1;
  bits<5> reg0;
  let Inst{31-27} = reg1;
  let Inst{26-21} = opCode;
  let Inst{20-16} = reg0;
  let Inst{15-11} = reg2;
  let Inst{10-1} = subOpCode;
  let Inst{0} = 0;
}

// Format XII in the official documentation
class ExtSubOpcodeInstr : RH850Instruction {
  bits<32> Inst;
  bits<6> opCode;
  bits<5> subOpCode0;
  bits<10> subOpCode1;
  bits<5> reg1;
  bits<5> reg0;
  let Inst{31-27} = reg0;
  let Inst{26-21} = opCode;
  let Inst{20-16} = subOpCode0;
  let Inst{15-11} = reg1;
  let Inst{10-1} = subOpCode1;
  let Inst{0} = 0;
}

// Format XIII in the official documentation
class StackInstr : RH850Instruction {
  bits<32> Inst;
  bits<5> opCode;
  bits<5> imm;
  bits<12> regList;
  bits<5> subOpCode;
  bits<5> reg;
  let Inst{31-27} = subOpCode;
  let Inst{26-22} = opCode;
  let Inst{21-17} = imm;
  let Inst{16-5} = regList;
  let Inst{4-0} = reg;
}

// Format XIV in the official documentation
class LoadStore48BitsInstr : RH850Instruction {
  bits<48> Inst;
  bits<6> opCode;
  bits<12> regList;
  bits<7> dispLow;
  bits<16> dispHigh;
  bits<4> subOpCode1;
  bits<5> subOpCode0;
  bits<5> reg0;
  bits<5> reg1;
  let Inst{47-43} = subOpCode0;
  let Inst{42-37} = opCode;
  let Inst{36-32} = reg0;
  let Inst{31-27} = reg1;
  let Inst{26-20} = dispLow;
  let Inst{19-16} = subOpCode1;
  let Inst{15-0} = dispHigh;
}

// Unofficial Format XV inferred from documentation
// 48Bits instruction for jumps.
class Jump48BitsInstr : RH850Instruction {
  bits<48> Inst;
  bits<6> opCode;
  bits<16> dispHigh;
  bits<16> dispLow;
  bits<5> reg0;
  bits<5> reg1;
  let Inst{47-43} = reg0;
  let Inst{42-37} = opCode;
  let Inst{36-32} = reg1;
  let Inst{31-16} = dispLow;
  let Inst{15-0} = dispHigh;
}

//-------------------------------------------------------------------//
// Format I
//-------------------------------------------------------------------//

class BinaryRegRegOp<string mnemonic, bits<6> opCodeBits> : RegRegInstr {
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins I32:$src0, I32:$src1);
  let AsmString = !strconcat(mnemonic, " $src0, $src1");
  bits<5> src0;
  bits<5> src1;
  let reg1 = src1;
  let reg0 = src0;
  let opCode = opCodeBits;
  let Constraints = "$dst = $src1";
}

//-------------------------------------------------------------------//
// Format II
//-------------------------------------------------------------------//

class BinaryRegImmOp<string mnemonic, bits<6> opCodeBits> : ImmRegInstr {
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins i32_5bitsImmediate:$srcImm, I32:$srcReg);
  let AsmString = !strconcat(mnemonic, " $srcImm, $srcReg");
  bits<5> srcImm;
  bits<5> srcReg;
  let reg = srcReg;
  let imm = srcImm;
  let opCode = opCodeBits;
  let Constraints = "$dst = $srcReg";
}

//-------------------------------------------------------------------//
// Format VI
//-------------------------------------------------------------------//

class BinaryRegRegSignedImmOp<string mnemonic, bits<6> opCodeBits> : ThreeOpInstr {
  let OutOperandList = (outs I32Dest: $dstReg);
  let InOperandList = (ins i32_16bitsImmediateSigned:$srcImm, I32: $srcReg);
  let AsmString = !strconcat(mnemonic, " $srcImm, $srcReg, $dstReg");
  bits<5> srcReg;
  bits<16> srcImm;
  bits<5> dstReg;
  let reg1 = dstReg;
  let reg0 = srcReg;
  let opCode = opCodeBits;
  let imm = srcImm;
}

class BinaryRegRegUnsignedImmOp<string mnemonic, bits<6> opCodeBits> : ThreeOpInstr {
  let OutOperandList = (outs I32Dest: $dstReg);
  let InOperandList = (ins i32_16bitsImmediateUnsigned:$srcImm, I32: $srcReg);
  let AsmString = !strconcat(mnemonic, " $srcImm, $srcReg, $dstReg");
  bits<5> srcReg;
  bits<16> srcImm;
  bits<5> dstReg;
  let reg1 = dstReg;
  let reg0 = srcReg;
  let opCode = opCodeBits;
  let imm = srcImm;
}

//-------------------------------------------------------------------//
// Format IX
//-------------------------------------------------------------------//

class BinaryRegSubOp<string mnemonic, bits<6> opCodeBits, bits<15> subOpCodeBits> : ExtRegInstr {
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins I32:$src0, I32:$src1);
  let AsmString = !strconcat(mnemonic, " $src0, $src1");
  bits<5> src0;
  bits<5> src1;
  let reg0 = src0;
  let reg1 = src1;
  let opCode = opCodeBits;
  let subOpCode = subOpCodeBits;
}

//-------------------------------------------------------------------//
// Format XI
//-------------------------------------------------------------------//

class ThreeReg2DstOp<string mnemonic, bits<6> opCodeBits, bits<10> subOpCodeBits> : ThreeRegInstr{
    let OutOperandList = (outs I32Dest:$dst0, I32Dest:$dst1);
    let InOperandList = (ins I32:$src0, I32:$src1, I32:$src2);
    let AsmString = !strconcat(mnemonic, " $src0, $src1, $src2");
    bits<5> src0;
    bits<5> src1;
    bits<5> src2;
    let reg0 = src1;
    let reg1 = src0;
    let reg2 = src2;
    let opCode = opCodeBits;
    let subOpCode = subOpCodeBits;
    let Uses = [SR];
    let Constraints = "$dst0 = $src1, $dst1 = $src2";
  }

class CondXISubInstr<string condition, bits<4> conditionEncoding> : ThreeRegInstr{
    string mnemonic;
    let OutOperandList = (outs I32Dest:$dst);
    let InOperandList = (ins I32:$src0, I32:$src1);
    let AsmString = !strconcat(mnemonic, !strconcat(condition, " $src0, $src1, $dst"));
    bits<5> src0;
    bits<5> src1;
    bits<5> dst;
    bits<6> subOpCodeFixBits;
    let reg2 = dst;
    let reg0 = src0;
    let reg1 = src1;
    let subOpCode{9-4} = subOpCodeFixBits;
    let subOpCode{3-0} = conditionEncoding;
    let Uses = [SR];
  }

class CondAliasMnemonic<
  string mnemonic,
  string aliasSuffix,
  string targetSuffix> :
    MnemonicAlias<
      !strconcat(mnemonic, aliasSuffix),
      !strconcat(mnemonic, targetSuffix)>;

multiclass BinaryCondReqReqToReq<
  string mnemonic,
  bits<6> opCodeBits,
  bits<6> subOpCodeFixBits> {
    let mnemonic = mnemonic,
        opCode = opCodeBits,
        subOpCodeFixBits = subOpCodeFixBits,
        Defs = [SR] in {
    def V : CondXISubInstr<"v", 0x0>;
    def C : CondXISubInstr<"c", 0x1>;
    def Z : CondXISubInstr<"z", 0x2>;
    def NH : CondXISubInstr<"nh", 0x3>;
    def S : CondXISubInstr<"s", 0x4>;
    def T : CondXISubInstr<"t", 0x5>;
    def Lt : CondXISubInstr<"lt", 0x6>;
    def Le : CondXISubInstr<"le", 0x7>;
    def NV : CondXISubInstr<"nv", 0x8>;
    def NC : CondXISubInstr<"nc", 0x9>;
    def NZ : CondXISubInstr<"nz", 0xA>;
    def H : CondXISubInstr<"h", 0xB>;
    def NS : CondXISubInstr<"ns", 0xC>;
    // NO D for adf and sbf
    def Ge : CondXISubInstr<"ge", 0xE>;
    def Gt : CondXISubInstr<"gt", 0xF>;
  }

  def L : CondAliasMnemonic<mnemonic, "l", "c">;
  def NL : CondAliasMnemonic<mnemonic, "nl", "nc">;
  def N : CondAliasMnemonic<mnemonic, "n", "s">;
  def P : CondAliasMnemonic<mnemonic, "p", "ns">;
}

//-------------------------------------------------------------------//
// Format XII
//-------------------------------------------------------------------//

class BinaryRegSubSubOp<string mnemonic, bits<6> opCodeBits, bits<5> subOpCode0Bits, bits<10> subOpCode1Bits> : ExtSubOpcodeInstr {
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins I32:$src0, I32:$src1);
  let AsmString = !strconcat(mnemonic, " $src0, $src1");
  bits<5> src0;
  bits<5> src1;
  let reg0 = src0;
  let reg1 = src1;
  let opCode = opCodeBits;
  let subOpCode0 = subOpCode0Bits;
  let subOpCode1 = subOpCode1Bits;
  let Constraints = "$dst = $src1";
}

//-------------------------------------------------------------------//
// Other formats
//-------------------------------------------------------------------//

class ConstantCode32BitsOp<string mnemonic, bits<32> instCode> : RH850Instruction {
  let OutOperandList = (outs);
  let InOperandList = (ins);
  let AsmString = mnemonic;
  bits<32> Inst;
  let Inst = instCode;
}

class ConstantCode16BitsOp<string mnemonic, bits<16> instCode> : RH850Instruction {
  let OutOperandList = (outs);
  let InOperandList = (ins);
  let AsmString = mnemonic;
  bits<16> Inst;
  let Inst = instCode;
}

multiclass BinaryRegRegOrImmOp<string mnemonic, bits<6> fromRegOpCode, bits<6> fromImmOpCode, list<Register> Defs = []> {
  let Defs = Defs in {
    def RegReg : BinaryRegRegOp<mnemonic, fromRegOpCode>;
    def RegImm : BinaryRegImmOp<mnemonic, fromImmOpCode>;
  }
}

multiclass BinaryOrTernaryRegOp<string mnemonic, bits<6> opCodeTwoRegs, bits<6> opCodeThreeRegs, bits<10> ThreeRegSubOpCode, list<Register> Defs = []> {
  let Defs = Defs in {
    def TwoRegs : BinaryRegRegOp<mnemonic, opCodeTwoRegs>;
    def ThreeRegs : ThreeReg2DstOp<mnemonic, opCodeThreeRegs, ThreeRegSubOpCode>;
  }
}
