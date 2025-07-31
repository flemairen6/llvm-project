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

#include "llvm/MC/MCInst.h"
#include "llvm/Support/ErrorHandling.h"

using namespace llvm;


#define DEBUG_TYPE "asm-printer"

void RH850InstPrinter::printInst(const MCInst *MI, uint64_t Address, StringRef Annot,
                 const MCSubtargetInfo &STI, raw_ostream &OS) {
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
#define PRINT_ALIAS_INSTR
#include "RH850GenAsmWriter.inc"
