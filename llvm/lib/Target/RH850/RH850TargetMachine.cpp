//===- RH850TargetMachine.cpp - Define TargetMachine for RH850 -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// Implements the info about RH850 target spec.
//
//===----------------------------------------------------------------------===//

#include "RH850TargetMachine.h"
#include "RH850TargetTransformInfo.h"
#include "TargetInfo/RH850TargetInfo.h"
#include "llvm/CodeGen/GlobalISel/IRTranslator.h"
#include "llvm/CodeGen/GlobalISel/InstructionSelect.h"
#include "llvm/CodeGen/GlobalISel/Legalizer.h"
#include "llvm/CodeGen/GlobalISel/RegBankSelect.h"
#include "llvm/CodeGen/TargetLoweringObjectFileImpl.h"
#include "llvm/CodeGen/TargetPassConfig.h"
#include "llvm/IR/Instruction.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/Support/CodeGen.h"
#include "llvm/Support/ErrorHandling.h"

using namespace llvm;

// Target registration boilerplate.
extern "C" LLVM_EXTERNAL_VISIBILITY void LLVMInitializeRH850Target() {
  RegisterTargetMachine<RH850TargetMachine> X(getTheRH850Target());
}

// TODO: Implement data layout.
static std::string computeDataLayout(const Triple &TT) {
  // To discuss:
  // - Native arithmetic types:
  // - There is load store for 8 -> 128 bytes but > 32
  //   is broken into 32 bit transactions.
  // - No dedicated ops for 8 bits, only dedicated multiplier for 16 bits
  //   mul, mac and add for 32 bits

  // TODO: add native floats if coprocessor is available
  return "e-p:32:32-n8:16:32-i8:8:32-i16:16:32-i32:32:32-i64:64:64-i128:64:64";
}

// TODO: What do we need here?
inline static Reloc::Model getEffectiveRelocModel(std::optional<Reloc::Model> RM) {
  return RM ? *RM : Reloc::Static;
}

RH850TargetMachine::RH850TargetMachine(const Target &T, const Triple &TT,
                                       StringRef CPU, StringRef FS,
                                       const TargetOptions &Options,
                                       std::optional<Reloc::Model> RM,
                                       std::optional<CodeModel::Model> CM,
                                       CodeGenOptLevel OL, bool JIT)
    : CodeGenTargetMachineImpl(T, computeDataLayout(TT), TT, CPU, FS, Options,
                               getEffectiveRelocModel(RM),
                               getEffectiveCodeModel(CM, CodeModel::Small), OL),
      TLOF(std::make_unique<TargetLoweringObjectFileELF>()) {
  setGlobalISel(true);
  setGlobalISelAbort(GlobalISelAbortMode::Enable);
  initAsmInfo();
}

namespace {
// RH850 Code Generator Pass Configuration Options.
class RH850PassConfig : public TargetPassConfig {
public:
  RH850PassConfig(RH850TargetMachine &TM, PassManagerBase &PM)
      : TargetPassConfig(TM, PM) {}

  RH850TargetMachine &getRH850TargetMachine() const {
    return getTM<RH850TargetMachine>();
  }

  bool addIRTranslator() override {
    addPass(new IRTranslator(getOptLevel()));
    return false;
  }

  bool addLegalizeMachineIR() override {
    addPass(new Legalizer());
    return false;
  }

  bool addRegBankSelect() override {
    addPass(new RegBankSelect());
    return false;
  }

  bool addGlobalInstructionSelect() override {
    addPass(new InstructionSelect(getOptLevel()));
    return false;
  }
};
} // namespace

TargetPassConfig *RH850TargetMachine::createPassConfig(PassManagerBase &PM) {
  return new RH850PassConfig(*this, PM);
}

const RH850Subtarget *
RH850TargetMachine::getSubtargetImpl(const Function &F) const {
  Attribute CPUAttr = F.getFnAttribute("target-cpu");
  Attribute FSAttr = F.getFnAttribute("target-features");

  StringRef CPU = CPUAttr.isValid() ? CPUAttr.getValueAsString() : TargetCPU;
  StringRef FS = FSAttr.isValid() ? FSAttr.getValueAsString() : TargetFS;

  // Eventually, we'll want to hook up a different subtarget based on at the
  // target feature, target cpu, and tune cpu attached to F, but as of now,
  // the target doesn't support anything fancy so we just have one subtarget
  // for everything.
  if (!SubtargetSingleton)
    SubtargetSingleton =
        std::make_unique<RH850Subtarget>(TargetTriple, CPU, FS, *this);
  return SubtargetSingleton.get();
}

TargetTransformInfo
RH850TargetMachine::getTargetTransformInfo(const Function &F) const {
  return TargetTransformInfo{std::make_unique<RH850TTIImpl>(this, F)};
}
