//===-- RH850InstrPrinter.cpp - RH850 Instruction Printer ------*- C++ -*--===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file implements the RH850 specific subclass of InstrPrinter.
//
//===----------------------------------------------------------------------===//

#include "RH850InstPrinter.h"
#include "RH850MCTargetDesc.h"
#include "RH850TargetMachine.h"

#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCRegister.h"
#include "llvm/Support/ErrorHandling.h"

#include <cassert>

using namespace llvm;

using llvm::RH850::RegList;

#define DEBUG_TYPE "asm-printer"

void RH850InstPrinter::printInst(const MCInst *MI, uint64_t Address,
                                 StringRef Annot, const MCSubtargetInfo &STI,
                                 raw_ostream &OS) {
  if (!PrintAliases || !printAliasInstr(MI, Address, OS))
    printInstruction(MI, Address, OS);
}

void RH850InstPrinter::printOperand(const MCInst *MI, unsigned OpNo, raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  if (Op.isReg()) {
    O << getRegisterName(Op.getReg());
    return;
  }
  if (Op.isImm()) {
    O << Op.getImm();
    return;
  }
  llvm_unreachable("Printing this kind of operand is not yet implemented.");
}

void RH850InstPrinter::printRegisterList(const MCInst *MI, uint64_t OpNo,
                                         raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  int64_t Value = Op.getImm();
  assert(RegList::isValidValue(Value));
  RegList List{static_cast<uint32_t>(Value)};
  auto PrintComma{false};
  if (Value == 0) {
    O << "0";
    return;
  }
  for (unsigned I = RH850::R20; I <= RH850::R31; ++I) {
    if (List.isSet(I)) {
      if (PrintComma) {
        O << ", ";
      } else {
        PrintComma = true;
      }
      MCRegister Reg = MCRegister::from(I);
      O << getRegisterName(Reg);
    }
  }
}

template <char C>
void RH850InstPrinter::printBracketedReg(const MCInst *MI, uint64_t OpNo,
                                         raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  MCRegister Reg = Op.getReg();
  O << "[" << getRegisterName(Reg) << "]";
  if constexpr (C != 0)
    O << C;
}

void RH850InstPrinter::printPosWidth(const MCInst *MI, uint64_t OpNo,
                                         raw_ostream &O) {
  auto Flag = static_cast<uint32_t>(MI->getOperand(OpNo).getImm());
  auto Operand = RH850::PosWidthOp::FromFlag(Flag);
  O << ((int) Operand.getLSBPos()) << ", " << ((int) Operand.getWidth());
}
#define PRINT_ALIAS_INSTR
#include "RH850GenAsmWriter.inc"
