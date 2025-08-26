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

class Signedness<string prefix, string completeName> {
  string Prefix = prefix;
  string Name = completeName;
}

def Signed : Signedness<"S", "Signed">;
def Unsigned : Signedness<"U", "Unsigned">;

class RH850ImmAsmOp<int bitwidth, Signedness signedness> : AsmOperandClass {
  let Name = "Imm" # bitwidth # "BitsI32" # signedness.Prefix;
  let ParserMethod = "tryParseImmXBits32<" # bitwidth #", SignSema::" # signedness.Name # ">";
  let PredicateMethod = "isImm<" # bitwidth # ", SignSema::" # signedness.Name # ">";
  let RenderMethod = "addImmOperand";
}

class RH850ImmediateOp<int bitwidth, Signedness signedness> : Operand<i32> {
  let ParserMatchClass = RH850ImmAsmOp<bitwidth, signedness>;
  let OperandType = "OPERAND_IMMEDIATE";
}

class RH850DispAsmOp<int bitwidth> : AsmOperandClass {
  let Name = "Disp" # bitwidth;
  let ParserMethod = "tryParseDisp<" # bitwidth #">";
  let PredicateMethod = "isDisp<" # bitwidth # ">";
  let RenderMethod = "addDispOperand";
}

class RH850DispOp<int bitwidth> : Operand<i32> {
  let ParserMatchClass = RH850DispAsmOp<bitwidth>;
  let OperandType = "OPERAND_IMMEDIATE";
}

def RH850NonZeroVec4AsmOp : AsmOperandClass {
  let Name = "NonZeroVec4AsmOp";
  let RenderMethod = "addNZVecOperand";
  let ParserMethod = "tryParseNonZeroVec";
}

def NonZeroV4Op : Operand<i32> {
  let ParserMatchClass = RH850NonZeroVec4AsmOp;
  let OperandType = "OPERAND_IMMEDIATE";
}

def Imm3UOperand : RH850ImmediateOp<3, Unsigned>;
def Imm4UOperand : RH850ImmediateOp<4, Unsigned>;
def Imm5UOperand : RH850ImmediateOp<5, Unsigned>;
def Imm5SOperand : RH850ImmediateOp<5, Signed>;
def Imm6UOperand : RH850ImmediateOp<6, Unsigned>;
def Imm7UOperand : RH850ImmediateOp<7, Unsigned>;
def Imm8UOperand : RH850ImmediateOp<8, Unsigned>;
def Imm9SOperand : RH850ImmediateOp<9, Signed>;
def Imm16SOperand : RH850ImmediateOp<16, Signed>;
def Imm16UOperand : RH850ImmediateOp<16, Unsigned>;
def Imm23UOperand : RH850ImmediateOp<23, Unsigned>;
def Imm32SOperand : RH850ImmediateOp<32, Signed>;
def Imm32UOperand : RH850ImmediateOp<32, Unsigned>;


def Disp8Operand : RH850DispOp<8>;
def Disp9Operand : RH850DispOp<9>;
def Disp16Operand : RH850DispOp<16>;
def Disp17Operand : RH850DispOp<17>;
def Disp22Operand : RH850DispOp<22>;
def Disp32Operand : RH850DispOp<32>;

// Necessary for BINS instruction
// This immediate encodes the two position of the range as
// Position and Width
def PosWidth : AsmOperandClass {
  let Name = "PosWidth";
  let ParserMethod = "tryParsePosWidth";
}

// A list of registers separated by comma. Used by dispose/restore multiple.
def RegListAsmOperand : AsmOperandClass {
  let Name = "RegList";
  let ParserMethod = "tryParseRegList";
}

def BracketedRegAsmOperand : AsmOperandClass {
  let Name = "BracketedReg";
  let ParserMethod = "tryParseBracketedReg";
}

def BracketedRegAsmOperandPos : AsmOperandClass {
  let Name = "BracketedRegPos";
  let ParserMethod = "tryParseBracketedReg<RegSign::Plus, AsmToken::TokenKind::Plus>";
}

def BracketedRegAsmOperandNeg : AsmOperandClass {
  let Name = "BracketedRegNeg";
  let ParserMethod = "tryParseBracketedReg<RegSign::Minus, AsmToken::TokenKind::Minus>";
}

def RH850RegList : Operand<i32> {
  let ParserMatchClass = RegListAsmOperand;
  let PrintMethod = "printRegisterList";
  let DecoderMethod = "DecodeRegListOperand";
}

// Encoded as MMMMKLLL[SubOpCode]
// (meaning from renesas pattern)
// With SubOpCode:
// - 00 if msb >= 16 && lsb >= 16
// - 01 if msb >= 16 && lsb < 16
// - 10 if msb < 16 && lsb < 16
def BitRangeOperand : Operand<i32> {
  let ParserMatchClass = PosWidth;
  let PrintMethod = "printPosWidth";
  let DecoderMethod = "DecodeBitRangeOperand";
}

class BracketRegOperand<RegisterClass regclass> : RegisterOperand<regclass> {
  let ParserMatchClass = BracketedRegAsmOperand;
  let PrintMethod = "printBracketedReg";
}

class BracketRegOperandPos<RegisterClass regclass> : RegisterOperand<regclass> {
  let ParserMatchClass = BracketedRegAsmOperandPos;
  let PrintMethod = "printBracketedReg<'+'>";
}

class BracketRegOperandNeg<RegisterClass regclass> : RegisterOperand<regclass> {
  let ParserMatchClass = BracketedRegAsmOperandNeg;
  let PrintMethod = "printBracketedReg<'-'>";
}

def BracketedI32 : BracketRegOperand<I32>;
def BracketedI32Dest : BracketRegOperand<I32Dest>;
def BracketedPosI32Dest : BracketRegOperandPos<I32Dest>;
def BracketedNegI32Dest : BracketRegOperandNeg<I32Dest>;

class CondAliasMnemonic<
  string mnemonic,
  string aliasSuffix,
  string targetSuffix> :
    MnemonicAlias<
      !strconcat(mnemonic, aliasSuffix),
      !strconcat(mnemonic, targetSuffix)>;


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
// Conditions
//-------------------------------------------------------------------//

class ConditionCase<string Name, bits<4> SRVal, list<string> synonyms = []> {
  string name = Name;
  bits<4> encoding = SRVal;
  list<string> aliases = synonyms;
}

def CondV : ConditionCase<"v", 0x0>;
def CondC : ConditionCase<"c", 0x1, ["l"]>;
def CondZ : ConditionCase<"z", 0x2>;
def CondNH : ConditionCase<"nh", 0x3>;
def CondN : ConditionCase<"n", 0x4, ["s"]>;
def CondT : ConditionCase<"t", 0x5>;
def CondLt : ConditionCase<"lt", 0x6>;
def CondLe : ConditionCase<"le", 0x7>;
def CondNV : ConditionCase<"nv", 0x8>;
def CondNC : ConditionCase<"nc", 0x9, ["nl"]>;
def CondNZ : ConditionCase<"nz", 0xA>;
def CondH : ConditionCase<"h", 0xB>;
def CondP : ConditionCase<"p", 0xC, ["ns"]>;
def CondSA : ConditionCase<"sa", 0xD>;
def CondGe : ConditionCase<"ge", 0xE>;
def CondGt : ConditionCase<"gt", 0xF>;

defvar AllCondsButSaturate = [CondV,
    CondC, CondZ, CondNH, CondN, CondT, CondLt,
    CondLe, CondNV, CondNC, CondNZ, CondH, CondP,
    CondGe, CondGt];

defvar AllConds = !listconcat(AllCondsButSaturate, [CondSA]);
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

class UnaryRegOp<string mnemonic, bits<6> opCodeBits,
                 dag OutOps = (outs)> : RegRegInstr {
  let OutOperandList = OutOps;
  let InOperandList = (ins I32:$reg0);
  let AsmString = mnemonic # " $reg0";
  let reg1 = 0b00000;
  let opCode = opCodeBits;
}

class UnaryRWOp<string mnemonic, bits<6> opCodeBits> :
        UnaryRegOp<mnemonic, opCodeBits, (outs I32Dest:$dst)> {
  let Constraints = "$dst = $reg0";
}

//-------------------------------------------------------------------//
// Format II
//-------------------------------------------------------------------//

class BinaryRegImmOp<string mnemonic, bits<6> opCodeBits> : ImmRegInstr {
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins Imm5SOperand:$srcImm, I32:$srcReg);
  let AsmString = !strconcat(mnemonic, " $srcImm, $srcReg");
  bits<5> srcImm;
  bits<5> srcReg;
  let reg = srcReg;
  let imm = srcImm;
  let opCode = opCodeBits;
  let Constraints = "$dst = $srcReg";
}

//-------------------------------------------------------------------//
// Format III (BCond)
//-------------------------------------------------------------------//

// Format III in the official documentation
class CondBranchInstr<ConditionCase cond> : RH850Instruction {
  bits<16> Inst;
  let InOperandList = (ins Disp9Operand: $disp);
  let OutOperandList = (outs);
  let AsmString = !strconcat("b", !strconcat(cond.name, ".9 $disp"));
  bits<4> opCode;
  bits<9> disp;
  let Inst{15-11} = disp{8-4};
  let Inst{10-7} = 0b1011;
  let Inst{6-4} = disp{3-1};
  let Inst{3-0} = cond.encoding;
}

//-------------------------------------------------------------------//
// Format IV
//-------------------------------------------------------------------//

class ShortLoadStoreOpCode4BitsOp<string mnemonic, bits<4> opCodeBits> : LoadStore16bitsInstr {
  let OutOperandList = (outs I32Dest: $reg);
  let InOperandList = (ins Imm7UOperand:$imm);
  let AsmString = !strconcat(mnemonic, " $imm, $reg");
  bits<7> imm;
  let disp = imm;
  let opCode = opCodeBits;
  let Uses = [R30];
}

class ShortLoadStoreOpCode7BitsOp<string mnemonic, bits<7> opCodeBits> : LoadStoreLongOpCodeInstr {
  let OutOperandList = (outs I32Dest: $reg);
  let InOperandList = (ins Imm4UOperand:$disp);
  let AsmString = !strconcat(mnemonic, " $disp, $reg");
  let opCode = opCodeBits;
  let Uses = [R30];
}

class ShortLoadStoreSubOpCodeOp<string mnemonic, bits<4> opCodeBits, bit subOpCodeBits> : LoadStore16bitsInstr {
  let OutOperandList = (outs I32Dest: $reg);
  let InOperandList = (ins Disp8Operand:$disp8);
  let AsmString = !strconcat(mnemonic, " $disp8, $reg");
  bits<8> disp8;
  let disp{6-1} = disp8{7-2};
  let disp{0} = subOpCodeBits;
  let opCode = opCodeBits;
  let Uses = [R30];
}

//-------------------------------------------------------------------//
// Format VI
//-------------------------------------------------------------------//

class BinaryRegRegSignedImmOp<string mnemonic, bits<6> opCodeBits> : ThreeOpInstr {
  let OutOperandList = (outs I32Dest: $dstReg);
  let InOperandList = (ins Imm16SOperand:$imm, I32: $srcReg);
  let AsmString = !strconcat(mnemonic, " $imm, $srcReg, $dstReg");
  bits<5> srcReg;
  bits<5> dstReg;
  let reg1 = dstReg;
  let reg0 = srcReg;
  let opCode = opCodeBits;
}

class BinaryRegRegUnsignedImmOp<string mnemonic, bits<6> opCodeBits> : ThreeOpInstr {
  let OutOperandList = (outs I32Dest: $dstReg);
  let InOperandList = (ins Imm16UOperand:$srcImm, I32: $srcReg);
  let AsmString = !strconcat(mnemonic, " $srcImm, $srcReg, $dstReg");
  bits<5> srcReg;
  bits<16> srcImm;
  bits<5> dstReg;
  let reg1 = dstReg;
  let reg0 = srcReg;
  let opCode = opCodeBits;
  let imm = srcImm;
}

class ExtendedCondBranchInstr<ConditionCase cond> : RH850Instruction {
  bits<32> Inst;
  let InOperandList = (ins Disp17Operand: $disp);
  let OutOperandList = (outs);
  let AsmString = !strconcat("b", !strconcat(cond.name, ".17 $disp"));
  bits<17> disp;
  let Inst{31-21} = 0b00000111111;
  let Inst{20}= disp{16};
  let Inst{19-16} = cond.encoding;
  let Inst{15-1} = disp{15-1};
  let Inst{0} = 1;
}

//-------------------------------------------------------------------//
// Format VII
//-------------------------------------------------------------------//

class LoadStore16BitsGenericOp<bits<6> opCodeBits> : LoadStore32BitsInstr {
  let InOperandList = (ins Imm16UOperand:$disp16, I32:$reg0, I32: $reg1);
  bits<16> disp16;
  let opCode = opCodeBits;
  let subOpCode = disp16{0};
  let disp = disp16;
}

class Load16BitsOp<string mnemonic, bits<6> opCodeBits> : LoadStore16BitsGenericOp<opCodeBits> {
  let OutOperandList = (outs I32Dest: $dst);
  let AsmString = !strconcat(mnemonic, " $disp16, $reg0, $reg1");
  let Constraints = "$dst = $reg1";
}
class Store16BitsOp<string mnemonic, bits<6> opCodeBits> : LoadStore16BitsGenericOp<opCodeBits> {
  let OutOperandList = (outs);
  let AsmString = !strconcat(mnemonic, " $reg1, $disp16, $reg0");
}

class Load16BitsConstraintOp<string mnemonic, bits<6> opCodeBits, bit Constraint> : Load16BitsOp<mnemonic, opCodeBits> {
  let subOpCode = Constraint;
}

class Store16BitsConstraintOp<string mnemonic, bits<6> opCodeBits, bit Constraint> : Store16BitsOp<mnemonic, opCodeBits> {
  let subOpCode = Constraint;
}

class LoadStoreRegRegOp<bits<11> opCodeBits, bits<11> subOpCodeBits> : RH850Instruction {
  bits<32> Inst;
  bits<5> src1;
  bits<5> src2;
  let InOperandList = (ins BracketedI32:$src1, I32: $src2);
  let Inst{31-21} = opCodeBits;
  let Inst{20-16} = src1;
  let Inst{15-11} = src2;
  let Inst{10-0} = subOpCodeBits;
}

class LoadRegRegOp<string mnemonic, bits<11> opCodeBits, bits<11> subOpCodeBits> : LoadStoreRegRegOp<opCodeBits, subOpCodeBits> {
  let OutOperandList = (outs I32Dest: $dst);
  let AsmString = !strconcat(mnemonic, " $src1, $src2");
  let Constraints = "$dst = $src2";
}

class StoreRegRegOp<string mnemonic, bits<11> opCodeBits, bits<11> subOpCodeBits> : LoadStoreRegRegOp<opCodeBits, subOpCodeBits> {
  let OutOperandList = (outs);
  let AsmString = !strconcat(mnemonic, " $src2, $src1");
}

class Imm5RegRegOp<string mnemonic, bits<6> opCodeBits, bits<11> subOpCodeBits> : RH850Instruction {
  bits<32> Inst;
  bits<5> imm5;
  bits<5> src1;
  bits<5> dst;
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins Imm5UOperand: $imm5, I32:$src1);
  let AsmString = !strconcat(mnemonic, " $imm5, $src1, $dst");
  let Inst{31-27} = src1;
  let Inst{26-21} = opCodeBits;
  let Inst{20-16} = imm5;
  let Inst{15-11} = dst;
  let Inst{10-0} = subOpCodeBits;
}

//-------------------------------------------------------------------//
// Format VIII
//-------------------------------------------------------------------//

class BitfieldTernaryOp<string mnemonic, bits<6> opCodeBits, bits<2> subOpCodeBits> : BitManipulationInstr {
  let OutOperandList = (outs);
  let InOperandList = (ins Imm3UOperand:$bit3, Disp16Operand:$disp16, I32: $src0);
  let AsmString = !strconcat(mnemonic, " $bit3, $disp16, $src0");
  bits<3> bit3;
  bits<16> disp16;
  bits<5> src0;
  let reg = src0;
  let opCode = opCodeBits;
  let subOpCode = subOpCodeBits;
  let bitSpec = bit3;
  let disp = disp16;
}

class BitfieldTernaryImmOp<string mnemonic, bits<6> opCodeBits, bits<2> subOpCodeBits> : BitManipulationInstr {
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins Imm3UOperand:$bit3, Imm16UOperand:$disp16, I32: $src0);
  let AsmString = !strconcat(mnemonic, " $bit3, $disp16, $src0");
  bits<3> bit3;
  bits<16> disp16;
  bits<5> src0;
  let reg = src0;
  let opCode = opCodeBits;
  let subOpCode = subOpCodeBits;
  let bitSpec = bit3;
  let disp = disp16;
}

//-------------------------------------------------------------------//
// Format IX
//-------------------------------------------------------------------//

class BinaryRegSubOp<string mnemonic, bits<6> opCodeBits, bits<15> subOpCodeBits> : ExtRegInstr {
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins I32:$src);
  let AsmString = !strconcat(mnemonic, " $src, $dst");
  bits<5> src;
  bits<5> dst;
  let reg0 = src;
  let reg1 = dst;
  let opCode = opCodeBits;
  let subOpCode = subOpCodeBits;
}

class BinaryBracketRegSubOp<string mnemonic, bits<6> opCodeBits, bits<15> subOpCodeBits> : ExtRegInstr {
  let OutOperandList = (outs);
  let InOperandList = (ins I32:$src0, BracketedI32:$src1);
  let AsmString = !strconcat(mnemonic, " $src0, $src1");
  bits<5> src0;
  bits<5> src1;
  let reg0 = src0;
  let reg1 = src1;
  let opCode = opCodeBits;
  let subOpCode = subOpCodeBits;
}

class SCHLikeOp<string mnemonic, bits<2> subOpCodeLowBits> : ExtRegInstr {
  let OutOperandList = (outs I32Dest: $reg2);
  let InOperandList = (ins I32:$reg1);
  let AsmString = mnemonic # " $reg1, $reg2";
  bits<5> reg2;
  let opCode = 0b111111;
  let subOpCode{14-10} = reg2;
  let subOpCode{9-2} = 0b01101100;
  let subOpCode{1-0} = subOpCodeLowBits;
  let reg0 = 0b00000;
}

//-------------------------------------------------------------------//
// Format XI
//-------------------------------------------------------------------//

// Base class for Load/Store operation with bracketed negative arguments.
// This class should not be used as is, the Load and Store sub-classes are to be used depending on the case.
class TwoRegsNegFormatXIOp<bits<6> opCodeBits, bits<10> subOpCodeBits, bits<5> constantReg1> : ThreeRegInstr{
    let InOperandList = (ins BracketedNegI32Dest:$reg0, I32:$reg2);
    let reg1 = constantReg1;
    let opCode = opCodeBits;
    let subOpCode = subOpCodeBits;
}

class TwoRegsNegLoadXIOp<string mnemonic, bits<6> opCodeBits, bits<10> subOpCodeBits, bits<5> constantReg1> :
    TwoRegsNegFormatXIOp<opCodeBits, subOpCodeBits, constantReg1> {
    let OutOperandList = (outs I32Dest:$dst0, I32Dest:$dst1);
    let AsmString = !strconcat(mnemonic, " $reg0, $reg2");
    let Constraints = "$dst0 = $reg0, $dst1 = $reg2";
}

class TwoRegsNegStoreXIOp<string mnemonic, bits<6> opCodeBits, bits<10> subOpCodeBits, bits<5> constantReg1> :
    TwoRegsNegFormatXIOp<opCodeBits, subOpCodeBits, constantReg1> {
    let OutOperandList = (outs I32Dest:$dst0);
    let AsmString = !strconcat(mnemonic, " $reg2, $reg0");
    let Constraints = "$dst0 = $reg0";
}

// Base class for Load/Store operation with bracketed positive arguments.
// This class should not be used as is, the Load and Store sub-classes are to be used depending on the case.
class TwoRegsPosFormatXIOp<bits<6> opCodeBits, bits<10> subOpCodeBits, bits<5> constantReg1> : ThreeRegInstr{
    let InOperandList = (ins BracketedPosI32Dest:$reg0, I32:$reg2);
    let reg1 = constantReg1;
    let opCode = opCodeBits;
    let subOpCode = subOpCodeBits;
}

class TwoRegsPosLoadXIOp<string mnemonic, bits<6> opCodeBits, bits<10> subOpCodeBits, bits<5> constantReg1> :
    TwoRegsPosFormatXIOp<opCodeBits, subOpCodeBits, constantReg1> {
    let OutOperandList = (outs I32Dest:$dst0, I32Dest:$dst1);
    let AsmString = !strconcat(mnemonic, " $reg0, $reg2");
    let Constraints = "$dst0 = $reg0, $dst1 = $reg2";
}

class TwoRegsPosStoreXIOp<string mnemonic, bits<6> opCodeBits, bits<10> subOpCodeBits, bits<5> constantReg1> :
    TwoRegsPosFormatXIOp<opCodeBits, subOpCodeBits, constantReg1> {
    let OutOperandList = (outs I32Dest:$dst0);
    let AsmString = !strconcat(mnemonic, " $reg2, $reg0");
    let Constraints = "$dst0 = $reg0";
}

class TwoRegsFormatXIOp<string mnemonic, bits<6> opCodeBits, bits<10> subOpCodeBits, bits<5> constantReg2> : ThreeRegInstr{
    let OutOperandList = (outs I32Dest: $dst);
    let InOperandList = (ins BracketedI32Dest:$src0, I32:$src1);
    let AsmString = !strconcat(mnemonic, " $src0, $src1");
    bits<5> src0;
    bits<5> src1;
    let reg1 = constantReg2;
    let reg0 = src0;
    let reg2 = src1;
    let opCode = opCodeBits;
    let subOpCode = subOpCodeBits;
    let Constraints = "$dst = $src0";
}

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

class ThreeRegOp<string mnemonic, bits<10> subOpCodeBits> : ThreeRegInstr {
    let InOperandList = (ins I32: $reg0, I32: $reg1);
    let OutOperandList = (outs I32Dest: $reg2);
    let AsmString = mnemonic # " $reg0, $reg1, $reg2";
    let opCode = 0b111111;
    let subOpCode = subOpCodeBits;
}

class CondXISubInstr<string mnemonic, bits<6> subOpCodeFixBits, ConditionCase condition> : ThreeRegInstr{
    let OutOperandList = (outs I32Dest:$dst);
    let InOperandList = (ins I32:$src0, I32:$src1);
    let AsmString = !strconcat(mnemonic,
        !strconcat(condition.name, " $src0, $src1, $dst"));
    bits<5> src0;
    bits<5> src1;
    bits<5> dst;
    let reg2 = dst;
    let reg0 = src0;
    let reg1 = src1;
    let subOpCode{9-4} = subOpCodeFixBits;
    let subOpCode{3-0} = condition.encoding;
    let Uses = [SR];
  }

multiclass BinaryCondReqReqToReq<
  string mnemonic,
  bits<6> opCodeBits,
  bits<6> subOpCodeFixBits,
  list<ConditionCase> conditions> {
  foreach condition = conditions in {
    let opCode = opCodeBits in {
      def !toupper(condition.name) : CondXISubInstr<mnemonic,
        subOpCodeFixBits,
        condition>;
    }

    foreach alias = condition.aliases in {
      def !toupper(alias) : CondAliasMnemonic<mnemonic, alias, condition.name>;
    }
  }
}

class RegRegExtInst <string mnemonic,
                     bits<6> opCode,
                     bits<6> subOpCode> : RH850Instruction {
  let OutOperandList = (outs I64Dest:$e3);
  let InOperandList = (ins I32:$r0, I32:$r1, I64:$e2);
  let AsmString = !strconcat(mnemonic, " $r0, $r1, $e2, $e3");

  bits<32> Inst;
  bits<5> r0;
  bits<5> r1;
  bits<4> e2;
  bits<4> e3;

  let Inst{31-27} = r1;
  let Inst{26-21} = opCode;
  let Inst{20-16} = r0;
  let Inst{15-12} = e2;
  let Inst{11} = 0b0;
  let Inst{10-5} = subOpCode;
  let Inst{4-1} = e3;
  let Inst{0} = 0b0;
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

class CondXIISubInstr<string mnemonic, bits<6> subOpCodeFixBits, ConditionCase condition> : ExtSubOpcodeInstr{
    let OutOperandList = (outs I32Dest:$dst);
    let InOperandList = (ins Imm5SOperand:$src0, I32:$src1);
    let AsmString = !strconcat(mnemonic,
        !strconcat(condition.name, " $src0, $src1, $dst"));
    bits<5> src0;
    bits<5> src1;
    bits<5> dst;
    let reg0 = src1;
    let subOpCode0 = src0;
    let reg1 = dst;
    let subOpCode1{9-4} = subOpCodeFixBits;
    let subOpCode1{3-0} = condition.encoding;
    let Uses = [SR];
}

multiclass BinaryCondImmReqToReq<
  string mnemonic,
  bits<6> opCodeBits,
  bits<6> subOpCodeFixBits,
  list<ConditionCase> conditions> {
  foreach condition = conditions in {
    let opCode = opCodeBits in {
      def !toupper(condition.name) : CondXIISubInstr<mnemonic,
        subOpCodeFixBits,
        condition>;
    }

    foreach alias = condition.aliases in {
      def !toupper(alias) : CondAliasMnemonic<mnemonic, alias, condition.name>;
    }
  }
}

//-------------------------------------------------------------------//
// Format XIV
//-------------------------------------------------------------------//

class LoadStore48BitsOp<bits<6> opCodeBits, bits<5> subOpCode0Bits, bits<4> subOpCode1Bits> : LoadStore48BitsInstr {
  // The displacement is represented as an immediate because it can be an odd number
  // while displacement usually can´t
  let InOperandList = (ins Imm23UOperand:$disp23, I32:$reg0, I32:$reg1);
  bits<23> disp23;
  let opCode = opCodeBits;
  let subOpCode0 = subOpCode0Bits;
  let subOpCode1 = subOpCode1Bits;
  let dispLow = disp23{6-0};
  let dispHigh = disp23{22-7};
}

class Load48BitsOp<string mnemonic, bits<6> opCodeBits, bits<5> subOpCode0Bits, bits<4> subOpCode1Bits> :
    LoadStore48BitsOp<opCodeBits, subOpCode0Bits, subOpCode1Bits> {
  let OutOperandList = (outs I32Dest: $dst);
  let AsmString = !strconcat(mnemonic, " $disp23, $reg0, $reg1");
  let Constraints = "$dst = $reg1";
}

class Store48BitsOp<string mnemonic, bits<6> opCodeBits, bits<5> subOpCode0Bits, bits<4> subOpCode1Bits> :
    LoadStore48BitsOp<opCodeBits, subOpCode0Bits, subOpCode1Bits> {
  let OutOperandList = (outs);
  let AsmString = !strconcat(mnemonic, " $reg1, $disp23, $reg0");
}

class Load48Bits5BitsSubOp<string mnemonic, bits<6> opCodeBits, bits<5> subOpCode0Bits, bits<5> subOpCode1Bits> : RH850Instruction {
  bits<48> Inst;
  bits<23> disp23;
  bits<5> src0;
  bits<5> src1;
  let OutOperandList = (outs I32Dest: $dst);
  let InOperandList = (ins Imm23UOperand:$disp23, I32:$src0, I32:$src1);
  let AsmString = !strconcat(mnemonic, " $disp23, $src0, $src1");
  let Constraints = "$dst = $src1";
  let Inst{47-43} = subOpCode0Bits;
  let Inst{42-37} = opCodeBits;
  let Inst{36-32} = src0;
  let Inst{31-27} = src1;
  let Inst{26-21} = disp23{6-1};
  let Inst{20-16} = subOpCode1Bits;
  let Inst{15-0} = disp23{22-7};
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

class SpOp<string mnemonic, bits<11> opCodeBits, bits<11> subOpCodeBits> : RH850Instruction {
  bits<32> Inst;
  bits<5> rh;
  bits<5> rt;
  let OutOperandList = (outs);
  let InOperandList = (ins I32:$rh, I32: $rt);
  let AsmString = !strconcat(mnemonic, " $rh, $rt");
  let Inst{31-21} = opCodeBits;
  let Inst{20-16} = rh;
  let Inst{15-11} = rt;
  let Inst{10-0} = subOpCodeBits;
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

multiclass BinaryOrTernaryDispOp<string mnemonic, bits<6> opCodeBits, bits<6> opCodeRegs, bits<2> subOpCodeBits, bits<15> subOpCodeRegs, list<Register> Defs = []> {
  let Defs = Defs in {
    def Bits : BitfieldTernaryOp<mnemonic, opCodeBits, subOpCodeBits>;
    def Regs : BinaryRegSubOp<mnemonic, opCodeRegs, subOpCodeRegs>;
  }
}

multiclass MulLike<string mnemonic, bits<6> ImmVsubOpCode, bits<10> RegVsubOpCode> {
  def RegReg : ThreeRegInstr {
  let OutOperandList = (outs I32Dest: $reg2, I32Dest: $reg3);
  let InOperandList = (ins I32:$reg0, I32: $reg1);
  let AsmString = mnemonic # " $reg0, $reg1, $reg2";
  let subOpCode = RegVsubOpCode;
  let Constraints = "$reg3 = $reg1";
  let opCode = 0b111111;
}

def ImmReg : ExtSubOpcodeInstr {
  let OutOperandList = (outs I32Dest: $reg1, I32Dest: $reg2);
  let InOperandList = (ins Imm9SOperand:$imm, I32: $reg0);
  let AsmString = mnemonic # " $imm, $reg0, $reg1";
  bits<9> imm;
  let subOpCode0 = imm{4-0};
  let subOpCode1{9-5} = ImmVsubOpCode{5-1};
  let subOpCode1{4-1} = imm{8-5};
  let subOpCode1{0} = ImmVsubOpCode{0};
  let Constraints = "$reg2 = $reg0";
  let opCode = 0b111111;
}
}

multiclass ShiftLikeOp<string mnemonic, bit shiftDirBit> {
  defvar immOpCode = {0b0101, shiftDirBit, 0b0};
  defvar subOpCodeBits = {0b0001, shiftDirBit, 0b0000};
  def RegReg : ExtRegInstr {
    let OutOperandList = (outs I32Dest: $dst);
    let InOperandList = (ins I32:$reg0, I32: $reg1);
    let AsmString = mnemonic # " $reg0, $reg1";
    let opCode = 0b111111;
    let subOpCode{14-10} = 0b00000;
    let subOpCode{9-1} = subOpCodeBits;
    let subOpCode{0} = 0;
    let Constraints = "$dst = $reg1";
  }
  def ThreeReg : ThreeRegOp<mnemonic, {subOpCodeBits, 0b1}>;
  def RegImm : BinaryRegImmOp<mnemonic, immOpCode>;
}
