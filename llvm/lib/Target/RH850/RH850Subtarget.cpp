//===-- RH850Subtarget.cpp - RH850 Subtarget Information ------*- C++ -*--===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file implements the RH850 specific subclass of TargetSubtargetInfo.
//
//===----------------------------------------------------------------------===//

#include "RH850.h"
#include "RH850Subtarget.h"
#include "RH850TargetMachine.h"
#include "GISel/RH850CallLowering.h"
#include "GISel/RH850LegalizerInfo.h"
#include "GISel/RH850RegisterBankInfo.h"

using namespace llvm;

#define DEBUG_TYPE "RH850-subtarget"

#define GET_SUBTARGETINFO_TARGET_DESC
#define GET_SUBTARGETINFO_CTOR
#include "RH850GenSubtargetInfo.inc"

RH850Subtarget::RH850Subtarget(const Triple &TT, StringRef CPU, StringRef FS,
const RH850TargetMachine &TM)
: RH850GenSubtargetInfo(TT, CPU, /*TuneCPU=*/"", FS),
TLInfo(TM, *this), RegisterInfo{}, FrameLowering{*this}, InstrInfo{*this} {
  CallLoweringInfo.reset(new RH850CallLowering(*getTargetLowering()));
  Legalizer.reset(new RH850LegalizerInfo(*this));
  auto *RBI = new RH850RegisterBankInfo(*getRegisterInfo());
  RegBankInfo.reset(RBI);
  InstrSelector.reset(RH850::createInstructionSelector(
      *static_cast<const RH850TargetMachine *>(&TM), *this, *RBI));
}

const CallLowering *RH850Subtarget::getCallLowering() const {
  return CallLoweringInfo.get();
}

const RegisterBankInfo * RH850Subtarget::getRegBankInfo() const {
  return RegBankInfo.get();
}

InstructionSelector *RH850Subtarget::getInstructionSelector() const {
  return InstrSelector.get();
}
