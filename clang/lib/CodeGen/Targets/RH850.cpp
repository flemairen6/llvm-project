//===- RH850.cpp ---------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "ABIInfoImpl.h"
#include "TargetInfo.h"
#include "clang/CodeGen/CGFunctionInfo.h"

using namespace clang;
using namespace clang::CodeGen;

//===----------------------------------------------------------------------===//
// RH850 ABI Implementation
//===----------------------------------------------------------------------===//

namespace {

class RH850ABIInfo : public DefaultABIInfo {
  static constexpr int GPRWidth{32};
public:
  RH850ABIInfo(CodeGenTypes &CGT) : DefaultABIInfo(CGT) {}

  ABIArgInfo classifyReturnType(QualType RetTy) const {
    return DefaultABIInfo::classifyReturnType(RetTy);
  }

  ABIArgInfo classifyArgumentType(QualType Ty) const {
    Ty = useFirstFieldIfTransparentUnion(Ty);

    // Structures with either a non-trivial destructor or a non-trivial
    // copy constructor are always passed indirectly.
    if (CGCXXABI::RecordArgABI RAA = getRecordArgABI(Ty, getCXXABI())) {
      return getNaturalAlignIndirect(
          Ty, /*AddrSpace=*/getDataLayout().getAllocaAddrSpace(),
          /*ByVal=*/RAA == CGCXXABI::RAA_DirectInMemory);
    }

    uint64_t Size = getContext().getTypeSize(Ty);

    // Ignore empty structs/unions whose size is zero. According to the calling
    // convention empty structs/unions are required to be sized types in C++.
    if (isEmptyRecord(getContext(), Ty, true) && Size == 0)
      return ABIArgInfo::getIgnore();

    // TODO expand here when supporting the FP Coprocessor

    if (Ty->isStructureOrClassType()) {
      ABIArgInfo Info = ABIArgInfo::getDirect();
      Info.setCanBeFlattened(false);
      return Info;
    }

    return DefaultABIInfo::classifyReturnType(Ty);
  }

  void computeInfo(CGFunctionInfo &FI) const override {
    if (!getCXXABI().classifyReturnType(FI))
      FI.getReturnInfo() = classifyReturnType(FI.getReturnType());

    for (auto &ArgInfo : FI.arguments())
      ArgInfo.info = classifyArgumentType(ArgInfo.type);
  }
};

class RH850TargetCodeGenInfo : public TargetCodeGenInfo {
public:
  RH850TargetCodeGenInfo(CodeGenTypes &CGT)
      : TargetCodeGenInfo(std::make_unique<RH850ABIInfo>(CGT)) {}
};

} // namespace

std::unique_ptr<TargetCodeGenInfo>
CodeGen::createRH850TargetCodeGenInfo(CodeGenModule &CGM) {
  return std::make_unique<RH850TargetCodeGenInfo>(CGM.getTypes());
}
