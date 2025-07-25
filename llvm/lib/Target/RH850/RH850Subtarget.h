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


#include "RH850FrameLowering.h"
#include "llvm/CodeGen/TargetSubtargetInfo.h"

#define GET_SUBTARGETINFO_HEADER
#include "RH850GenSubtargetInfo.inc"

namespace llvm {
class StringRef;
class RH850TargetMachine;

class RH850Subtarget : public RH850GenSubtargetInfo {
  using RH850GenSubtargetInfo::RH850GenSubtargetInfo;

  static void ParseSubtargetFeatures(StringRef CPU, StringRef TuneCPU, StringRef FS);
};
} // namespace llvm

#endif // LLVM_LIB_TARGET_RH850_RH850SUBTARGET_H
