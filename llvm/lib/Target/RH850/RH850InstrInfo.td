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

// Target-independent type requirements, but with target-specific formats.
def SDT_CallSeqStart : SDCallSeqStart<[SDTCisVT<0, i32>,
                                       SDTCisVT<1, i32>]>;
def SDT_CallSeqEnd   : SDCallSeqEnd<[SDTCisVT<0, i32>,
                                     SDTCisVT<1, i32>]>;
def rh850_call : SDNode<"RH850ISD::CALL",
                        SDTypeProfile<0, -1, [SDTCisVT<0, i32>]>,
                        [SDNPHasChain, SDNPOptInGlue, SDNPOutGlue,SDNPVariadic]>;

let Defs = [R3], Uses = [R3], hasSideEffects=1, isCodeGenOnly=1 in {
def ADJCALLSTACKDOWN : RH850Instruction {
  let InOperandList = (ins i32imm:$amt1, i32imm:$amt2);
  let OutOperandList = (outs);
  let isPseudo = 1;
  let Size = 4;
  let Pattern = [(SDNode<"ISD::CALLSEQ_START", SDT_CallSeqStart,
                           [SDNPHasChain, SDNPOutGlue]> timm:$amt1, timm:$amt2)];
}
def ADJCALLSTACKUP   : RH850Instruction {
  let InOperandList = (ins i32imm:$amt1, i32imm:$amt2);
  let OutOperandList = (outs);
  let isPseudo = 1;
  let Size = 4;
  let Pattern = [(SDNode<"ISD::CALLSEQ_END", SDT_CallSeqEnd,
                           [SDNPHasChain, SDNPOptInGlue, SDNPOutGlue]> timm:$amt1, timm:$amt2)];
}
} // Defs = [R3], Uses = [R3]


def CallSymbol : AsmOperandClass {
  let Name = "CallSymbol";
  let RenderMethod = "addImmOperands";
  let DiagnosticType = "InvalidCallSymbol";
  let DiagnosticString = "operand must be a bare symbol name";
  let ParserMethod = "parseCallSymbol";
}

// A bare symbol used in call/tail only.
def call_symbol : Operand<i32> {
  let ParserMatchClass = CallSymbol;
}

let isCall = 1, isPseudo = 1, Defs = [R31], Uses = [R3] in
def CALL : RH850Instruction {
  let InOperandList = (ins call_symbol:$tgt);
  let OutOperandList = (outs);
  let AsmString = "call $tgt";
  let Namespace = "RH850";
}

def : Pat<(rh850_call tglobaladdr:$func), (CALL tglobaladdr:$func)>;

let Defs = [SR] in {

  def AddI : BinaryRegRegSignedImmOp<"addi", 0b110000,
          [(set I32Dest:$reg1, (add I32:$reg0, Imm16SOperand:$imm))]>;
  def And : BinaryRegRegOp<"and", 0b001010,
          [(set I32Dest:$dst, (and I32:$reg0, I32:$reg1))]>;
  def AndI : BinaryRegRegUnsignedImmOp<"andi", 0b110110,
          [(set I32Dest:$reg1, (and I32:$reg0, Imm16UOperand:$imm))]>;

  def Bins : ExtRegInstr {
    let opCode = 0b111111;
    let OutOperandList = (outs I32Dest: $dst);
    let InOperandList = (ins I32:$reg0, BitRangeOperand:$range, I32:$reg1);
    let AsmString = "bins $reg0, $range, $reg1";
    bits<10> range;
    let subOpCode{14-11} = range{9-6};
    let subOpCode{10} = range{5};
    let subOpCode{9-6} = 0b0001;
    let subOpCode{5-4} = range{1-0};
    let subOpCode{3} = 1;
    let subOpCode{2-0} = range{4-2};
  }

  def Bsh : BinaryRegSubSubOp<"bsh", 0b111111, 0b00000, 0b0110100001>;
  def Bsw : BinaryRegSubSubOp<"bsw", 0b111111, 0b00000, 0b0110100010>;
  def Clipb : BinaryRegSubOp<"clip.b", 0b111111, 0b000000000000100>;
  def Clipbu : BinaryRegSubOp<"clip.bu", 0b111111, 0b000000000000101>;
  def Cliph : BinaryRegSubOp<"clip.h", 0b111111, 0b000000000000110>;
  def Cliphu : BinaryRegSubOp<"clip.hu", 0b111111, 0b000000000001110>;
  def Cll : ConstantCode32BitsOp<"cll", 0b11111111111111111111000101100000>;
  def Ctret : ConstantCode32BitsOp<"ctret", 0b00000111111000000000000101000100>;
  def Di : ConstantCode32BitsOp<"di", 0b00000111111000000000000101100000>;
  def Div : ThreeReg2DstOp<"div", 0b111111, 0b0101100000>;
  def Divhu : ThreeReg2DstOp<"divhu", 0b111111, 0b0101000001>;
  def Divq: ThreeReg2DstOp<"divq", 0b111111, 0b0101111110>;
  def Divqu: ThreeReg2DstOp<"divqu", 0b111111, 0b0101111111>;
  def Divu: ThreeReg2DstOp<"divu", 0b111111, 0b0101100001>;
  def Ei : ConstantCode32BitsOp<"ei", 0b10000111111000000000000101100000>;
  def Eiret : ConstantCode32BitsOp<"eiret", 0b00000111111000000000000101001000>;
  def Feret : ConstantCode32BitsOp<"feret", 0b00000111111000000000000101001010>;
  def Hsh : BinaryRegSubSubOp<"hsh", 0b111111, 0b00000, 0b0110100011>;
  def Hsw : BinaryRegSubSubOp<"hsw", 0b111111, 0b00000, 0b0110100010>;
  def Not: BinaryRegRegOp<"not", 0b000001>;
  def Not1VIII : BitfieldTernaryImmOp<"not1", 0b111110, 0b01>;
  def Not1IX : BinaryBracketRegSubOp<"not1", 0b111111, 0b000000001110001>;
  def Or : BinaryRegRegOp<"or", 0b001000>;
  def Ori : BinaryRegRegSignedImmOp<"ori", 0b110100>;
  def Resbank : ConstantCode32BitsOp<"resbank", 0b00000111111000001000000101100000>;
  def SarTwoRegs : ExtRegInstr {
    let InOperandList = (ins I32: $reg0);
    let OutOperandList = (outs I32Dest: $reg1);
    let subOpCode = 0b000000001010000;
    let opCode = 0b111111;
    let AsmString = "sar $reg0, $reg1";
  }
  def SarRegImm : BinaryRegImmOp<"sar", 0b010101>;
  defm ShL : ShiftLikeOp<"shl", 0b1>;
  defm ShR : ShiftLikeOp<"shr", 0b0>;
  def Rotl1 : LoadStore32BitsInstr {
    bits<5> imm5;
    bits<5> dst;
    let OutOperandList = (outs I32Dest: $dst);
    let InOperandList = (ins Imm5UOperand: $imm5, I32:$reg1);
    let AsmString = "rotl $imm5, $reg1, $dst";
    let opCode = 0b111111;
    let reg0 = imm5;
    let disp{15-11} = dst;
    let disp{10-0} = 0b00011000100;
  }
  def Rotl2 : ThreeRegOp<"rotl", 0b0001100011>;
  def SarThreeRegs : ThreeRegOp<"sar", 0b0001010001>;
  def SatAddThreeRegs : ThreeRegOp<"satadd", 0b0111011101>;
  def SatSubRegReg : BinaryRegRegOp<"satsub", 0b000101>;
  def SatSubRThreeRegs : ThreeRegOp<"satsub", 0b0111001101>;
  def SatSubI : BinaryRegRegSignedImmOp<"satsubi", 0b110011>;
  def SatSubR : BinaryRegRegOp<"satsubr", 0b000100>;
  def Sch0L : SCHLikeOp<"sch0l", 0b10>;
  def Sch0R : SCHLikeOp<"sch0r", 0b00>;
  def Sch1L : SCHLikeOp<"sch1l", 0b11>;
  def Sch1R : SCHLikeOp<"sch1r", 0b01>;
  def Set1VIII: BitfieldTernaryDispOp<"set1", 0b111110, 0b00>;
  def Set1IX: BinaryBracketRegSubOp<"set1", 0b111111, 0b000000001110000>;
  def Sub : BinaryRegRegOp<"sub", 0b001101>;
  def Subr : BinaryRegRegOp<"subr", 0b001100>;
  def Tst : BinaryRegRegOp<"tst", 0b001011>;
  def Tst1VIII: BitfieldTernaryDispOp<"tst1", 0b111110, 0b11>;
  def Tst1IX: BinaryBracketRegSubOp<"tst1", 0b111111, 0b000000001110011>;
  def Xor : BinaryRegRegOp<"xor", 0b001001>;
  def XorI : BinaryRegRegUnsignedImmOp<"xori", 0b110101>;
}

defm Add : BinaryRegRegOrImmOp<"add",
                               0b001110,
                               0b010010,
                               [SR],
                               [(set I32Dest:$dst, (add I32:$reg0, I32:$reg1))],
                               [(set I32Dest:$dst, (add I32:$reg, Imm5SOperand:$imm))]>;
defm AdF : BinaryCondReqReqToReq<"adf", 0b111111, 0b011101, AllCondsButSaturate>;
def BT : RH850Instruction {
  bits<16> Inst;
  let InOperandList = (ins Disp9Operand: $disp);
  let OutOperandList = (outs);
  let AsmString = "bt $disp";
  bits<4> opCode;
  bits<9> disp;
  let Inst{15-11} = disp{8-4};
  let Inst{10-7} = 0b1011;
  let Inst{6-4} = disp{3-1};
  let Inst{3-0} = CondT.encoding;
}
def BR : CondAliasMnemonic<"b", "r", "t">;

def CallT : RH850Instruction {
  bits<16> Inst;
  bits<6> imm;
  let InOperandList = (ins Imm6UOperand: $imm);
  let OutOperandList = (outs);
  let AsmString = "callt $imm";
  let Inst{15-6} = 0b0000001000;
  let Inst{5-0} = imm;
}

defm Cmp : BinaryRegRegOrImmOp<"cmp", 0b001111, 0b010011, [SR]>;
defm Cmov : BinaryCondReqReqToReq<"cmov", 0b111111, 0b011001, AllConds>; // Cmov using reg/reg/reg args
defm Cmovi : BinaryCondImmReqToReq<"cmov", 0b111111, 0b011000, AllConds>; // Cmov using imm/reg/reg args
defm Clr1 : BinaryOrTernaryDispOp<"clr1", 0b111110, 0b111111, 0b10, 0b000000001110010, [SR]>;
def Dispose : RH850Instruction {
  bits<32> Inst;
  bits<5> imm;
  bits<12> reglist;
  let InOperandList = (ins Imm6UOperand: $imm, RH850RegList: $reglist);
  let OutOperandList = (outs);
  let AsmString = "dispose $imm, $reglist";
  let Inst{31-22} = 0b0000011001;
  let Inst{21-17} = imm;
  let Inst{16-5} = reglist;
  let Inst{4-0} = 0;
}

def DisposeReg : RH850Instruction {
  bits<32> Inst;
  bits<5> imm;
  bits<5> reg;
  bits<12> reglist;
  let InOperandList = (ins Imm6UOperand: $imm,
                           RH850RegList: $reglist,
                           BracketedI32Dest: $reg);
  let OutOperandList = (outs);
  let AsmString = "dispose $imm, $reglist, $reg";
  let Inst{31-22} = 0b0000011001;
  let Inst{21-17} = imm;
  let Inst{16-5} = reglist;
  let Inst{4-0} = reg;
}

defm Divh : BinaryOrTernaryRegOp<"divh", 0b000010, 0b111111, 0b0101000000, [SR]>;
def Fetrap : RH850Instruction {
  bits<16> Inst;
  bits<4> vector;
  let InOperandList = (ins NonZeroV4Op: $vector);
  let OutOperandList = (outs);
  let AsmString = "fetrap $vector";
  let Inst{15} = 0;
  let Inst{14-11} = vector;
  let Inst{10-0} = 0b00001000000;
}

def JarlV : RH850Instruction {
  bits<32> Inst;
  bits<5> dst;
  bits<22> disp;
  let InOperandList = (ins Disp22Operand: $disp);
  let OutOperandList = (outs I32Dest: $dst);
  let AsmString = "jarl $disp, $dst";
  let Inst{31-27} = dst;
  let Inst{26-22} = 0b11110;
  let Inst{21-0} = disp;
  let isCall = 1;
}

def JarlXV : Jump48BitsInstr {
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins Disp32Operand:$disp32, I32:$src);
  let AsmString = "jarl.l $disp32, $src";
  bits<32> disp32;
  bits<5> src;
  let reg0 = 0b00000;
  let reg1 = src;
  let opCode = 0b010111;
  let dispHigh = disp32{31-16};
  let dispLow = disp32{15-0};
  let Constraints = "$dst = $src";
}

def JmpOneReg : RH850Instruction {
  bits<16> Inst;
  bits<5> reg;
  let InOperandList = (ins BracketedI32Dest: $reg);
  let OutOperandList = (outs);
  let AsmString = "jmp $reg";
  let Inst{15-5} = 0b00000000011;
  let Inst{4-0} = reg;
}

def JmpXV : Jump48BitsInstr {
  let OutOperandList = (outs);
  let InOperandList = (ins Disp32Operand:$disp32, BracketedI32Dest:$src);
  let AsmString = "jmp $disp32, $src";
  bits<32> disp32;
  bits<5> src;
  let reg0 = 0b00000;
  let reg1 = src;
  let opCode = 0b110111;
  let dispHigh = disp32{31-16};
  let dispLow = disp32{15-0};
}

def JrV : RH850Instruction {
  bits<32> Inst;
  bits<22> disp;
  let InOperandList = (ins Disp22Operand: $disp);
  let OutOperandList = (outs);
  let AsmString = "jr $disp";
  let Inst{31-22} = 0b0000011110;
  let Inst{21-0} = disp;
}

def JrXV : Jump48BitsInstr {
  let OutOperandList = (outs);
  let InOperandList = (ins Disp32Operand:$disp32);
  let AsmString = "jr.l $disp32";
  bits<32> disp32;
  let reg0 = 0b00000;
  let reg1 = 0b00000;
  let opCode = 0b010111;
  let dispHigh = disp32{31-16};
  let dispLow = disp32{15-0};
}

def MovEA : BinaryRegRegSignedImmOp<"movea", 0b110001>;
def MovHi : BinaryRegRegSignedImmOp<"movhi", 0b110010>;
def MovRegReg : RegRegInstr {
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins I32:$reg0);
  let AsmString = "mov $reg0, $dst";
  bits<5> dst;
  let reg1 = dst;
  let opCode = 0b000000;
}

def MovImm5Reg : BinaryRegImmOp<"mov", 0b010000>;
def MovImm32Reg : Jump48BitsInstr {
  let OutOperandList = (outs I32Dest: $reg1);
  let InOperandList = (ins Imm32SOperand:$imm32);
  let AsmString = "mov.l $imm32, $reg1";
  bits<32> imm32;
  let reg0 = 0b00000;
  let opCode = 0b110001;
  let dispHigh = imm32{31-16};
  let dispLow = imm32{15-0};
  let Pattern = [(set I32Dest:$reg1, Imm32SOperand:$imm32)];
}

defm Mul : MulLike<"mul", 0b010010, 0b0100010000>;

defm Mulh : BinaryRegRegOrImmOp<"mulh", 0b000111, 0b010111, [SR]>;
def MulHi : BinaryRegRegSignedImmOp<"mulhi", 0b110111>;
defm Mulu : MulLike<"mulu", 0b010011, 0b0100010001>;

defm Sbf : BinaryCondReqReqToReq<"sbf", 0b111111, 0b011100, AllCondsButSaturate>;

def Halt : ConstantCode32BitsOp<"halt", 0b00000111111000000000000101001000>;
def JarlXI : ThreeRegInstr{
    let OutOperandList = (outs I32Dest: $reg2);
    let InOperandList = (ins BracketedI32Dest:$reg0);
    let AsmString = "jarl $reg0, $reg2";
    let reg1 = 0b11000;
    let opCode = 0b111111;
    let subOpCode = 0b0010110000;
}

def MAC : RegRegExtInst<"mac", 0b111111, 0b011110>;
def MACU : RegRegExtInst<"macu", 0b111111, 0b011111>;
def LdbVII : Load16BitsOp<"ld.b", 0b111000>;
def LdbXIP : TwoRegsPosLoadXIOp<"ld.b", 0b111111, 0b0110111000, 0b00010>;
def LdbXIN : TwoRegsNegLoadXIOp<"ld.b", 0b111111, 0b0110111000, 0b00100>;
def LdbXIV : Load48BitsOp<"ld.b.l", 0b111100, 0b00000, 0b0101>;
def LdbuVII : RH850Instruction {
  bits<32> Inst;
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins Disp16Operand:$disp16, I32:$src1, I32Dest: $src2);
  let AsmString = "ld.bu $disp16, $src1, $src2";
  bits<16> disp16;
  bits<5> src1;
  bits<5> src2;
  let Inst{31-27} = src2;
  let Inst{26-22} = 0b11110;
  let Inst{21} = disp16{0};
  let Inst{20-16} = src1;
  let Inst{15-1} = disp16{15-1};
  let Inst{0} = 1;
  let Constraints = "$dst = $src2";
}

def LdbuXIP : TwoRegsPosLoadXIOp<"ld.bu", 0b111111, 0b0110111000, 0b00011>;
def LdbuXIN : TwoRegsNegLoadXIOp<"ld.bu", 0b111111, 0b0110111000, 0b00101>;
def LdbuXIV : Load48BitsOp<"ld.bu.l", 0b111101, 0b00000, 0b0101>;
def Lddw : Load48Bits5BitsSubOp<"ld.dw", 0b111101, 0b00000, 0b01001>;
def LdhVII: Load16BitsConstraintOp<"ld.h", 0b111001, 0b0>;
def LdhXIV : Load48Bits5BitsSubOp<"ld.h.l", 0b111100, 0b00000, 0b00111>;
def LdhXIP : TwoRegsPosLoadXIOp<"ld.h", 0b111111, 0b0110111010, 0b00010>;
def LdhXIN : TwoRegsNegLoadXIOp<"ld.h", 0b111111, 0b0110111010, 0b00100>;
def LdhuVII: Load16BitsConstraintOp<"ld.hu", 0b111111, 0b1>;
def LdhuXIV : Load48Bits5BitsSubOp<"ld.hu.l", 0b111101, 0b00000, 0b00111>;
def LdhuXIP : TwoRegsPosLoadXIOp<"ld.hu", 0b111111, 0b0110111010, 0b00010>;
def LdhuXIN : TwoRegsNegLoadXIOp<"ld.hu", 0b111111, 0b0110111010, 0b00100>;
def LdwVII : Load16BitsConstraintOp<"ld.w", 0b111001, 0b1>;
def LdwXIV : Load48Bits5BitsSubOp<"ld.w.l", 0b111100, 0b00000, 0b01001>;
def LdwXIP : TwoRegsPosLoadXIOp<"ld.w", 0b111111, 0b0110111100, 0b00010>;
def LdwXIN : TwoRegsNegLoadXIOp<"ld.w", 0b111111, 0b0110111100, 0b00100>;
def Ldlbu : LoadRegRegOp<"ldl.bu", 0b00001111111, 0b01101110000>;
def Ldlhu : LoadRegRegOp<"ldl.hu", 0b00001111111, 0b01101110100>;
def Ldlw : LoadRegRegOp<"ldl.w", 0b00000111111, 0b01101111000>;
def Loop : RH850Instruction {
  bits<32> Inst;
  bits<16> disp;
  bits<5> reg;
  // By the official documentation, there is no restriction
  // on which register to use.
  // FIXME: Double check that it is true since it sounds wrong
  let InOperandList = (ins I32: $reg, Disp16Operand: $disp);
  let OutOperandList = (outs I32: $dst);
  let AsmString = "loop $reg, $disp";
  let Inst{31-21} = 0b00000110111;
  let Inst{20-16} = reg;
  let Inst{15-0} = disp;
  let Inst{0} = 1;
  let Constraints = "$dst = $reg";
}

def Nop : ConstantCode16BitsOp<"nop", 0b0000000000000000>;
def Popsp: SpOp<"popsp", 0b01100111111, 0b00101100000>;
def Prepare : RH850Instruction {
  bits<32> Inst;
  bits<5> imm;
  bits<12> regList;
  let OutOperandList = (outs);
  let InOperandList = (ins RH850RegList: $regList, Imm5UOperand: $imm);
  let AsmString = "prepare $regList, $imm";
  let Inst{31-22} = 0b0000011110;
  let Inst{21-17} = imm;
  let Inst{16-5} = regList;
  let Inst{4-0} = 0b00001;
  let Defs = [R3];
}

def PrepareSP : RH850Instruction {
  bits<32> Inst;
  bits<5> imm;
  bits<12> regList;
  let OutOperandList = (outs);
  let InOperandList = (ins RH850RegList: $regList, Imm5UOperand: $imm);
  let AsmString = "prepare.sp $regList, $imm";
  let Inst{31-22} = 0b0000011110;
  let Inst{21-17} = imm;
  let Inst{16-5} = regList;
  let Inst{4-0} = 0b00011;
  let Defs = [R3, R30];
}

def PrepareI16Se : RH850Instruction {
  bits<48> Inst;
  bits<5> imm5;
  bits<12> regList;
  bits<16> imm16;
  let OutOperandList = (outs);
  let InOperandList = (ins RH850RegList: $regList, Imm5UOperand: $imm5, Imm16SOperand: $imm16);
  let AsmString = "prepare.lo $regList, $imm5, $imm16";
  let Inst{47-38} = 0b0000011110;
  let Inst{37-33} = imm5;
  let Inst{32-21} = regList;
  let Inst{20-16} = 0b01011;
  let Inst{15-0} = imm16;
  let Defs = [R3, R30];
}

def PrepareI16Hi : RH850Instruction {
  bits<48> Inst;
  bits<5> imm5;
  bits<12> regList;
  bits<16> imm16;
  let OutOperandList = (outs);
  let InOperandList = (ins RH850RegList: $regList, Imm5UOperand: $imm5, Imm16UOperand: $imm16);
  let AsmString = "prepare.hi $regList, $imm5, $imm16";
  let Inst{47-38} = 0b0000011110;
  let Inst{37-33} = imm5;
  let Inst{32-21} = regList;
  let Inst{20-16} = 0b10011;
  let Inst{15-0} = imm16;
  let Defs = [R3, R30];
}

def PrepareI32 : RH850Instruction {
  bits<64> Inst;
  bits<5> imm5;
  bits<12> regList;
  bits<32> imm32;
  let OutOperandList = (outs);
  let InOperandList = (ins RH850RegList: $regList, Imm5UOperand: $imm5, Imm32UOperand: $imm32);
  let AsmString = "prepare.dw $regList, $imm5, $imm32";
  let Inst{63-54} = 0b0000011110;
  let Inst{53-49} = imm5;
  let Inst{48-37} = regList;
  let Inst{36-32} = 0b11011;
  let Inst{31-16} = imm32{15-0};
  let Inst{15-0} = imm32{31-16};
  let Defs = [R3, R30];
}

def Pushsp: SpOp<"pushsp", 0b01000111111, 0b00101100000>;
def Rie : ConstantCode16BitsOp<"rie", 0b0000000001000000>;
def RieImm : RH850Instruction {
  bits<32> Inst;
  bits<5> imm5;
  bits<4> imm4;
  let OutOperandList = (outs);
  let InOperandList = (ins Imm5UOperand:$imm5, Imm4UOperand: $imm4);
  let AsmString = "rie $imm5, $imm4";
  let Inst{31-27} = imm5;
  let Inst{26-20} = 0b1111111;
  let Inst{19-16} = imm4;
  let Inst{15-0} = 0;
}

defm SatAdd : BinaryRegRegOrImmOp<"satadd", 0b000110, 0b010001, [SR]>;
def Sldb : ShortLoadStoreOpCode4BitsOp<"sld.b", 0b0110>;
def Sldbu : ShortLoadStoreOpCode7BitsOp<"sld.bu", 0b0000110>;
def Sldh : ShortLoadStoreOpCode4BitsOp<"sld.h", 0b1000>;
def Sldhu : ShortLoadStoreOpCode7BitsOp<"sld.hu", 0b0000111>;
def Sldw : ShortLoadStoreSubOpCodeOp<"sld.w", 0b1010, 0b0>;
def Snooze : ConstantCode32BitsOp<"snooze", 0b00001111111000000000000100100000>;
def Sttb : ShortLoadStoreOpCode4BitsOp<"stt.b", 0b0111>;
def Stth : ShortLoadStoreOpCode4BitsOp<"stt.h", 0b1001>;
def Sttw : ShortLoadStoreSubOpCodeOp<"stt.w", 0b1010, 0b1>;
def StbVII : Store16BitsOp<"st.b", 0b111010>;
def StbXIP : TwoRegsPosStoreXIOp<"st.b", 0b111111, 0b0110111001, 0b00010>;
def StbXIN : TwoRegsNegStoreXIOp<"st.b", 0b111111, 0b0110111001, 0b00100>;
def StbXIV : Store48BitsOp<"st.b.l", 0b111100, 0b00000, 0b1101>;
def Stdw: Store48BitsOp<"st.dw", 0b111101, 0b00000, 0b1111>;
def SthVII : Store16BitsConstraintOp<"st.h", 0b111011, 0b0>;
def SthXIP : TwoRegsPosStoreXIOp<"st.h", 0b111111, 0b0110111011, 0b00010>;
def SthXIN : TwoRegsNegStoreXIOp<"st.h", 0b111111, 0b0110111011, 0b00100>;
def SthXIV : Store48BitsOp<"st.h.l", 0b111101, 0b00000, 0b1101>;
def StwVII : Store16BitsConstraintOp<"st.w", 0b111011, 0b1>;
def StwXIP : TwoRegsPosStoreXIOp<"st.w", 0b111111, 0b0110111101, 0b00010>;
def StwXIN : TwoRegsNegStoreXIOp<"st.w", 0b111111, 0b0110111101, 0b00100>;
def StwXIV : Store48BitsOp<"st.w.l", 0b111100, 0b00000, 0b1111>;
def Stcb : StoreRegRegOp<"stc.b", 0b00000111111, 0b01101110010>;
def Stch : StoreRegRegOp<"stc.h", 0b00000111111, 0b01101110110>;
def Stcw : StoreRegRegOp<"stc.w", 0b00000111111, 0b01101111010>;
def Synce : ConstantCode16BitsOp<"synce", 0b0000000000011101>;
def Synci : ConstantCode16BitsOp<"synci", 0b0000000000011100>;
def Syncm : ConstantCode16BitsOp<"syncm", 0b0000000000011110>;
def Syncp : ConstantCode16BitsOp<"syncp", 0b0000000000011111>;

foreach cond = !listremove(AllConds, [CondT]) in {
  def B#!toupper(cond.name)#17 : ExtendedCondBranchInstr<cond>;
  def B#!toupper(cond.name)#9 : CondBranchInstr<cond>;
}

foreach cond = !listremove(AllConds, [CondT, CondN, CondP]) in {
 foreach alias = cond.aliases in {
    def B#!toupper(alias)#17 : MnemonicAlias<
      "b" # alias # ".17",
      "b" # cond.name # ".17">;
    def B#!toupper(alias)#9 : MnemonicAlias<
      "b" # alias # ".9",
      "b" # cond.name # ".9">;
  }
}

class SasfInst<ConditionCase cond> : RH850Instruction {
  bits<32> Inst;
  bits<5> src;
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins I32:$src);
  let AsmString = "sasf" # cond.name # " $src";
  let Inst{31-27} = src;
  let Inst{26-20} = 0b1111110;
  let Inst{19-16} = cond.encoding;
  let Inst{15-0} = 0b0000001000000000;
  let Constraints = "$dst = $src";
}

multiclass SasfFullCondOp {
  foreach condition = AllConds in {
    def !toupper(condition.name) : SasfInst<condition>;
    foreach alias = condition.aliases in {
      def !toupper(alias) : CondAliasMnemonic<"sasf", alias, condition.name>;
    }
  }
}

class SetfInst<ConditionCase cond> : RH850Instruction {
  bits<32> Inst;
  bits<5> dst;
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins);
  let AsmString = !strconcat("setf", !strconcat(cond.name, " $dst"));
  let Inst{31-27} = dst;
  let Inst{26-20} = 0b1111110;
  let Inst{19-16} = cond.encoding;
  let Inst{15-0} = 0;
}

multiclass SetfFullCondOp {
  foreach condition = AllConds in {
    def !toupper(condition.name) : SetfInst<condition>;
    foreach alias = condition.aliases in {
      def !toupper(alias) : CondAliasMnemonic<"setf", alias, condition.name>;
    }
  }
}

defm Sasf: SasfFullCondOp;
defm Setf: SetfFullCondOp;
def Switch : UnaryRegOp<"switch", 0b000010> ;
def SXB : UnaryRWOp<"sxb", 0b000101>;
def SXH : UnaryRWOp<"sxh", 0b000111>;
def Syscall : RH850Instruction {
  bits<32> Inst;
  bits<8> vector;
  let InOperandList = (ins Imm8UOperand:$vector);
  let OutOperandList = (outs);
  let AsmString = "syscall $vector";
  let Inst{31-21} = 0b11010111111;
  let Inst{20-16} = vector{4-0};
  let Inst{15-14} = 0b00;
  let Inst{13-11} = vector{7-5};
  let Inst{10-0} = 0b00101100000;
}

def Trap : RH850Instruction {
  bits<32> Inst;
  bits<5> vector;
  let InOperandList = (ins Imm5UOperand:$vector);
  let OutOperandList = (outs);
  let AsmString = "trap $vector";
  let Inst{31-21} = 0b00000111111;
  let Inst{20-16} = vector{4-0};
  let Inst{15-0} = 0b0000000100000000;
}
def ZXB : UnaryRWOp<"zxb", 0b000100>;
def ZXH : UnaryRWOp<"zxh", 0b000110>;
