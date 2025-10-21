//===-- RH850AsmPrinter.cpp - RH850 LLVM assembly writer ------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file contains a printer that converts from our internal representation
// of machine-dependent LLVM code to the RH850 assembly language.
//
//===----------------------------------------------------------------------===//

#include "TargetInfo/RH850TargetInfo.h"
#include "llvm/CodeGen/AsmPrinter.h"
#include "llvm/CodeGen/MachineInstr.h"
#include "llvm/CodeGen/MachineOperand.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCStreamer.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/Support/Compiler.h"
#include "llvm/Support/ErrorHandling.h"
using namespace llvm;

#define DEBUG_TYPE "asm-printer"

namespace {
class RH850AsmPrinter : public AsmPrinter {
public:
  explicit RH850AsmPrinter(TargetMachine &TM,
                           std::unique_ptr<MCStreamer> Streamer)
      : AsmPrinter(TM, std::move(Streamer)) {}
  void emitInstruction(const MachineInstr *MI) override;
  bool lowerOperand(const MachineOperand& MO, MCOperand& OutMCO);

};

bool RH850AsmPrinter::lowerOperand(const MachineOperand& MO, MCOperand& OutMCO) {
  using MOType = MachineOperand::MachineOperandType;
  switch(MO.getType()) {
      default:
        llvm_unreachable("Unknown operand type");
     case MOType::MO_Register:
       if (MO.isImplicit())
         return false;
       OutMCO = MCOperand::createReg(MO.getReg());
       break;
      case MOType::MO_FrameIndex:
        OutMCO = MCOperand::createImm(MO.getIndex());
        break;
      case MOType::MO_Immediate:
        OutMCO = MCOperand::createImm(MO.getImm());
        break;
      case MachineOperand::MO_RegisterMask:
        // Regmasks are like implicit defs.
        return false;
      case MOType::MO_GlobalAddress:
        auto* MSym = getSymbolPreferLocal(*MO.getGlobal());
        const MCExpr *ME = MCSymbolRefExpr::create(MSym, OutContext);
        OutMCO = MCOperand::createExpr(ME);
        break;
  }
  return true;
}

bool lowerRH850MachineInstrToMCInst(const MachineInstr *MI, MCInst &OutMCI, RH850AsmPrinter &Printer) {
  OutMCI.setOpcode(MI->getOpcode());
  for (const MachineOperand & MO : MI->operands()) {
    MCOperand MCOp;
    if (Printer.lowerOperand(MO, MCOp)) {
      OutMCI.addOperand(MCOp);
    }
  }
  return true;
}

} // namespace

void RH850AsmPrinter::emitInstruction(const MachineInstr *MI) {
  MCInst Tmp;
  lowerRH850MachineInstrToMCInst(MI, Tmp, *this);
  OutStreamer->emitInstruction(Tmp, getSubtargetInfo());
}

extern "C" LLVM_EXTERNAL_VISIBILITY void LLVMInitializeRH850AsmPrinter() {
  RegisterAsmPrinter<RH850AsmPrinter> X{getTheRH850Target()};
}
