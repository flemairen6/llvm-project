//===--- RH850.h - Declare RH850 target feature support ---------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file declares RH850 TargetInfo objects.
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_CLANG_LIB_BASIC_TARGETS_RH850_H
#define LLVM_CLANG_LIB_BASIC_TARGETS_RH850_H

#include "clang/Basic/TargetInfo.h"
#include "llvm/TargetParser/Triple.h"

namespace clang::targets {
class LLVM_LIBRARY_VISIBILITY RH850TargetInfo : public TargetInfo {
public:
  RH850TargetInfo(const llvm::Triple &Triple, const TargetOptions &);

  void getTargetDefines(const LangOptions &Opts,
                        MacroBuilder &Builder) const override;

  BuiltinVaListKind getBuiltinVaListKind() const override {
    return TargetInfo::VoidPtrBuiltinVaList;
  }

  llvm::SmallVector<clang::Builtin::InfosShard>
  getTargetBuiltins() const override { return {};};
  bool
  validateAsmConstraint(const char *&,
                        clang::TargetInfo::ConstraintInfo &) const override {
    return false;
  }

  std::string_view getClobbers() const override { return ""; }

  llvm::ArrayRef<const char *> getGCCRegNames() const override { return {}; }

  llvm::ArrayRef<clang::TargetInfo::GCCRegAlias>
  getGCCRegAliases() const override {
    return {};
  }
};
} // namespace clang::targets

#endif // LLVM_CLANG_LIB_BASIC_TARGETS_RH850_H
