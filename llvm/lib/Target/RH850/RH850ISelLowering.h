//===-- RH850ISelLowering.h - RH850 DAG Lowering Interface ------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
///
/// \file
/// This file defines the interfaces that RH850 uses to lower LLVM code into a
/// selection DAG.
///
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_RH850_RH850ISELLOWERING_H
#define LLVM_LIB_TARGET_RH850_RH850ISELLOWERING_H

#include "llvm/CodeGen/TargetLowering.h"

namespace llvm {

class RH850Subtarget;
class RH850TargetMachine;
class RH850TargetLowering : public llvm::TargetLowering {
public:
  explicit RH850TargetLowering(const RH850TargetMachine &TM,
                               const RH850Subtarget &STI);
};

} // namespace llvm

#endif // LLVM_LIB_TARGET_RH850_RH850ISELLOWERING_H
