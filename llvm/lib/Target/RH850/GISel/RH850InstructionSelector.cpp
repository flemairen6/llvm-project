//===- RH850InstructionSelector.cpp ------------------------------*- C++ -*-==//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
/// \file
/// This file implements the targeting of the InstructionSelector class for
/// RH850.
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/RH850MCTargetDesc.h"
#include "RH850.h"
#include "RH850InstrInfo.h"
#include "RH850RegisterBankInfo.h"
#include "RH850Subtarget.h"
#include "RH850TargetMachine.h"
#include "llvm/CodeGen/GlobalISel/GIMatchTableExecutorImpl.h"
#include "llvm/CodeGen/GlobalISel/InstructionSelector.h"
#include "llvm/CodeGen/GlobalISel/MachineIRBuilder.h"
#include "llvm/CodeGen/MachineFunction.h"
#include "llvm/CodeGen/MachineOperand.h"
#include "llvm/CodeGen/Register.h"
#include "llvm/MC/MCInst.h"
#include "llvm/Support/Debug.h"

#define DEBUG_TYPE "RH850-gisel"

using namespace llvm;

namespace {

#define GET_GLOBALISEL_PREDICATE_BITSET
#include "RH850GenGlobalISel.inc"
#undef GET_GLOBALISEL_PREDICATE_BITSET

class RH850InstructionSelector : public InstructionSelector {
public:
  RH850InstructionSelector(const RH850TargetMachine &TM,
                           const RH850Subtarget &STI,
                           const RH850RegisterBankInfo &RBI);

  void setupMF(MachineFunction &MF, GISelValueTracking *VT,
               CodeGenCoverage *CoverageInfo, ProfileSummaryInfo *PSI,
               BlockFrequencyInfo *BFI) override {
    InstructionSelector::setupMF(MF, VT, CoverageInfo, PSI, BFI);
    MRI = &MF.getRegInfo();
  }

  bool select(MachineInstr &I) override;
  static const char *getName() { return DEBUG_TYPE; }

private:
  /// tblgen generated 'select' implementation that is used as the initial
  /// selector for the patterns that do not require complex C++.
  bool selectImpl(MachineInstr &I, CodeGenCoverage &CoverageInfo) const;
  bool handleCall(MachineInstr &I) const;

  const RH850InstrInfo &TII;
  const RH850RegisterInfo &TRI;
  const RH850RegisterBankInfo &RBI;

#define GET_GLOBALISEL_PREDICATES_DECL
#include "RH850GenGlobalISel.inc"
#undef GET_GLOBALISEL_PREDICATES_DECL

#define GET_GLOBALISEL_TEMPORARIES_DECL
#include "RH850GenGlobalISel.inc"
#undef GET_GLOBALISEL_TEMPORARIES_DECL
};

} // namespace

#define GET_GLOBALISEL_IMPL
#include "RH850GenGlobalISel.inc"
#undef GET_GLOBALISEL_IMPL

RH850InstructionSelector::RH850InstructionSelector(
    const RH850TargetMachine &TM, const RH850Subtarget &STI,
    const RH850RegisterBankInfo &RBI)
    : TII(*STI.getInstrInfo()), TRI(*STI.getRegisterInfo()), RBI(RBI),
#define GET_GLOBALISEL_PREDICATES_INIT
#include "RH850GenGlobalISel.inc"
#undef GET_GLOBALISEL_PREDICATES_INIT
#define GET_GLOBALISEL_TEMPORARIES_INIT
#include "RH850GenGlobalISel.inc"
#undef GET_GLOBALISEL_TEMPORARIES_INIT
{
}

bool RH850InstructionSelector::handleCall(MachineInstr &I) const {
  MachineIRBuilder MB{I};
  auto MIB = MB.buildInstr(RH850::JarlV);
  MIB->addOperand(MachineOperand::CreateReg(llvm::Register{RH850::R31}, true));
  MIB->addOperand(I.getOperand(0));
  MIB->copyImplicitOps(*MF, I);
  I.removeFromParent();
  return true;
}

bool RH850InstructionSelector::select(MachineInstr &I) {
  if (!isPreISelGenericOpcode(I.getOpcode()) && I.getOpcode() != RH850::CALL)
    return true;
  switch (I.getOpcode()) {
  default:
    return selectImpl(I, *CoverageInfo);
  case RH850::CALL:
    return handleCall(I);
  }
}

namespace llvm {
InstructionSelector *
RH850::createInstructionSelector(const RH850TargetMachine &TM,
                                 const RH850Subtarget &Subtarget,
                                 const RH850RegisterBankInfo &RBI) {
  return new RH850InstructionSelector(TM, Subtarget, RBI);
}
} // namespace llvm
