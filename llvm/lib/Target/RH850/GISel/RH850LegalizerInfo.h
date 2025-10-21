//===- RH850LegalizerInfo.h --------------------------------------*- C++ -*-==//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
/// \file
/// This file declares the targeting of the Machinelegalizer class for RH850
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_RH850_GISEL_RH850MACHINELEGALIZER_H
#define LLVM_LIB_TARGET_RH850_GISEL_RH850MACHINELEGALIZER_H

#include "llvm/CodeGen/GlobalISel/LegalizerInfo.h"

namespace llvm {
class MachineIRBuilder;
class GISelChangeObserver;

class RH850Subtarget;

/// This class provides the information for the RH850 target legalizer for
/// GlobalISel.
class RH850LegalizerInfo : public LegalizerInfo {
  const RH850Subtarget &ST;

public:
  RH850LegalizerInfo(const RH850Subtarget &ST);
};
} // namespace llvm
#endif
