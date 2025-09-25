//===-- RH850MCTargetDesc.cpp - RH850 Target Descriptions -----*- C++ -*---===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file provides RH850 specific target descriptions.
//
//===----------------------------------------------------------------------===//

#include "RH850MCTargetDesc.h"
#include "RH850InstPrinter.h"
#include "TargetInfo/RH850TargetInfo.h"

#include "llvm/MC/MCAsmInfo.h"
#include "llvm/MC/MCAsmInfoELF.h"
#include "llvm/MC/MCInstrAnalysis.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/MCTargetOptions.h"
#include "llvm/MC/TargetRegistry.h"

#define GET_INSTRINFO_MC_DESC
#define ENABLE_INSTR_PREDICATE_VERIFIER
#include "RH850GenInstrInfo.inc"

#define GET_SUBTARGETINFO_MC_DESC
#include "RH850GenSubtargetInfo.inc"

#define GET_REGINFO_MC_DESC
#include "RH850GenRegisterInfo.inc"

using namespace llvm;

static MCSubtargetInfo *createRH850SubtargetInfo(const Triple &TT,
                                                 StringRef CPU, StringRef FS) {
  return createRH850MCSubtargetInfoImpl(TT, CPU, /*TuneCPU*/ CPU, FS);
}

static MCInstrInfo *createRH850CInstrInfo() { return new MCInstrInfo(); }

static MCRegisterInfo *createRH850CRegisterInfo(const Triple &Triple) {
  auto regInfo = new MCRegisterInfo();
  InitRH850MCRegisterInfo(regInfo, RH850::R3);
  return regInfo;
}

static MCAsmInfo *createRH850MCAsmInfo(const MCRegisterInfo &MRI,
                                       const Triple &TT,
                                       const MCTargetOptions &Options) {
  return new MCAsmInfo;
}

static MCInstPrinter *createRH850InstPrinter(const Triple &T,
                                             unsigned SyntaxVariant,
                                             const MCAsmInfo &MAI,
                                             const MCInstrInfo &MII,
                                             const MCRegisterInfo &MRI) {
  return new RH850InstPrinter{MAI, MII, MRI};
}

extern "C" LLVM_EXTERNAL_VISIBILITY void LLVMInitializeRH850TargetMC() {
  Target &RH850Target = getTheRH850Target();
  TargetRegistry::RegisterMCSubtargetInfo(RH850Target,
                                          createRH850SubtargetInfo);
  TargetRegistry::RegisterMCInstrInfo(RH850Target, createRH850CInstrInfo);
  TargetRegistry::RegisterMCRegInfo(RH850Target, createRH850CRegisterInfo);
  TargetRegistry::RegisterMCAsmInfo(RH850Target, createRH850MCAsmInfo);
  TargetRegistry::RegisterMCInstPrinter(RH850Target,
                                        createRH850InstPrinter);
  TargetRegistry::RegisterMCCodeEmitter(RH850Target, createRH850MCCodeEmitter);
  TargetRegistry::RegisterMCAsmBackend(RH850Target, createRH850AsmBackend);
}
