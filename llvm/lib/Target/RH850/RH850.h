//===-- RH850.h - Top-level interface for SPIR-V representation -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_RH850_RH850_H
#define LLVM_LIB_TARGET_RH850_RH850_H

#include "MCTargetDesc/RH850MCTargetDesc.h"
#include "llvm/Target/TargetMachine.h"

namespace llvm {

class InstructionSelector;
class RH850TargetMachine;
class RH850Subtarget;
class RH850RegisterBankInfo;

namespace RH850 {

InstructionSelector *createInstructionSelector(const RH850TargetMachine &,
                                               const RH850Subtarget &,
                                               const RH850RegisterBankInfo &);
}
} // namespace llvm
#endif // LLVM_LIB_TARGET_RH850_RH850_H
