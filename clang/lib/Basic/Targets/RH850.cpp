//===--- RH850.cpp - Implement RH850 target feature support ---------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file implements RH850 TargetInfo objects.
//
//===----------------------------------------------------------------------===//

#include "RH850.h"


using namespace clang::targets;

void RH850TargetInfo::getTargetDefines(const LangOptions &Opts,
                                       MacroBuilder &Builder) const {}

RH850TargetInfo::RH850TargetInfo(const llvm::Triple &Triple,
                                 const TargetOptions &)
    : TargetInfo(Triple) {
  // To discuss:
  // - Native arithmetic types:
  // - There is load store for 8 -> 128 bytes but > 32
  //   is broken into 32 bit transactions.
  // - No dedicated ops for 8 bits, only dedicated multiplier for 16 bits
  //   mul, mac and add for 32 bits

  // TODO: add native floats if copprocessor is available
  resetDataLayout(
      "e-p:32:32-n8:16:32-i8:8:32-i16:16:32-i32:32:32-i64:64:64-i128:64:64");
}
