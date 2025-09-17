//==- RH850TargetTransformInfo.cpp - RH850 specific TTI pass -*- C++ -*-==//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
/// \file
/// This file implements a TargetTransformInfo analysis pass specific to the
/// RH850 target machine. It uses the target's detailed information to provide
/// more precise answers to certain TTI queries, while letting the target
/// independent and default TTI implementations handle the rest.
///
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_RH850_RH850TARGETTRANSFORMINFO_H
#define LLVM_LIB_TARGET_RH850_RH850TARGETTRANSFORMINFO_H

#include "RH850Subtarget.h"
#include "RH850TargetMachine.h"
#include "llvm/Analysis/TargetTransformInfo.h"
#include "llvm/CodeGen/BasicTTIImpl.h"

namespace llvm {

class RH850TTIImpl : public BasicTTIImplBase<RH850TTIImpl> {
  using BaseT = BasicTTIImplBase<RH850TTIImpl>;
  using TTI = TargetTransformInfo;

  friend BaseT;

  // Supply the minimum required APIs.
  const RH850Subtarget &ST;
  const RH850TargetLowering &TLI;

  const RH850Subtarget *getST() const { return &ST; }
  const RH850TargetLowering *getTLI() const { return &TLI; }

public:
  explicit RH850TTIImpl(const RH850TargetMachine *TM, const Function &F)
      : BaseT(TM, F.getDataLayout()), ST(*TM->getSubtargetImpl(F)),
        TLI(*ST.getTargetLowering()) {}
};

} // end namespace llvm
#endif // LLVM_LIB_TARGET_RH850_RH850TARGETTRANSFORMINFO_H
