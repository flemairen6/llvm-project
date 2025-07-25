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
#include "TargetInfo/RH850TargetInfo.h"
#include "llvm/MC/MCInstrAnalysis.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/TargetRegistry.h"

#define GET_INSTRINFO_MC_DESC
#define ENABLE_INSTR_PREDICATE_VERIFIER
#include "RH850GenInstrInfo.inc"

#define GET_SUBTARGETINFO_MC_DESC
#include "RH850GenSubtargetInfo.inc"

#define GET_REGINFO_MC_DESC
#include "RH850GenRegisterInfo.inc"
