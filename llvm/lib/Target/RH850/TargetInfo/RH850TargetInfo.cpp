//===-- RH850TargetInfo.cpp - RH850 Target Implementation ----*- C++ -*---===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "TargetInfo/RH850TargetInfo.h"
#include "llvm/MC/TargetRegistry.h"

using namespace llvm;

Target &llvm::getTheRH850Target() {
  static Target TheRH850Target;
  return TheRH850Target;
}

extern "C" LLVM_EXTERNAL_VISIBILITY void LLVMInitializeRH850TargetInfo() {
  RegisterTarget<Triple::rh850> X(getTheRH850Target(), "rh850",
                                    "Renesas RH850", "RH850");
}

// FIXME: Temporary stub - this function must be defined for linking
// to succeed and will be called unconditionally by llc, so must be a no-op.
// Remove once this function is properly implemented.
extern "C" void LLVMInitializeRH850TargetMC() {}
