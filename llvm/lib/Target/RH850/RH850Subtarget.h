//===-- RH850Subtarget.h - RH850 Subtarget Information --------*- C++ -*--===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file declares the RH850 specific subclass of TargetSubtargetInfo.
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_RH850_RH850SUBTARGET_H
#define LLVM_LIB_TARGET_RH850_RH850SUBTARGET_H

#include "RH850ISelLowering.h"

#include "RH850FrameLowering.h"
#include "RH850InstrInfo.h"
#include "RH850RegisterInfo.h"
#include "llvm/CodeGen/GlobalISel/CallLowering.h"
#include "llvm/CodeGen/GlobalISel/InstructionSelector.h"
#include "llvm/CodeGen/GlobalISel/LegalizerInfo.h"
#include "llvm/CodeGen/TargetSubtargetInfo.h"

#include <memory>

#define GET_SUBTARGETINFO_HEADER
#include "RH850GenSubtargetInfo.inc"

namespace llvm {
class StringRef;
class RH850TargetMachine;
class RH850InstrInfo;
class RH850Subtarget : public RH850GenSubtargetInfo {
private:
  RH850TargetLowering TLInfo;
  RH850RegisterInfo RegisterInfo;
  RH850FrameLowering FrameLowering;
  RH850InstrInfo InstrInfo;

  std::unique_ptr<CallLowering> CallLoweringInfo;
  std::unique_ptr<LegalizerInfo> Legalizer;
  std::unique_ptr<RegisterBankInfo> RegBankInfo;
  std::unique_ptr<InstructionSelector> InstrSelector;

public:
  RH850Subtarget(const Triple &TT, StringRef CPU, StringRef FS,
                 const RH850TargetMachine &TM);

  const RH850InstrInfo *getInstrInfo() const override { return &InstrInfo; }
  const RH850TargetLowering *getTargetLowering() const override {
    return &TLInfo;
  }

  const RH850RegisterInfo *getRegisterInfo() const override {
    return &RegisterInfo;
  }

  const RH850FrameLowering *getFrameLowering() const override {
    return &FrameLowering;
  }

  const LegalizerInfo *getLegalizerInfo() const override {
    return Legalizer.get();
  }

  const CallLowering *getCallLowering() const override;
  const RegisterBankInfo *getRegBankInfo() const override;
  InstructionSelector *getInstructionSelector() const override;
  static void ParseSubtargetFeatures(StringRef CPU, StringRef TuneCPU, StringRef FS);
};
} // namespace llvm

#endif // LLVM_LIB_TARGET_RH850_RH850SUBTARGET_H
