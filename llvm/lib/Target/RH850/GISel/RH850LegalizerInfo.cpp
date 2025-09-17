//===- RH850LegalizerInfo.h --------------------------------------*- C++ -*-==//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
/// \file
/// This file implements the targeting of the Machinelegalizer class for RH850
//===----------------------------------------------------------------------===//

#include "RH850LegalizerInfo.h"
#include "RH850Subtarget.h"
#include "llvm/CodeGen/GlobalISel/LegalizerHelper.h"
#include "llvm/CodeGen/GlobalISel/LegalizerInfo.h"
#include "llvm/CodeGen/GlobalISel/MIPatternMatch.h"
#include "llvm/CodeGen/GlobalISel/MachineIRBuilder.h"
#include "llvm/CodeGen/TargetOpcodes.h"
#include "llvm/CodeGenTypes/LowLevelType.h"
#include "llvm/Support/Debug.h"
#include "llvm/Support/ErrorHandling.h"

#define DEBUG_TYPE "h2blb-legalinfo"

using namespace llvm;
using namespace LegalizeActions;
using namespace MIPatternMatch;

RH850LegalizerInfo::RH850LegalizerInfo(const RH850Subtarget &ST) : ST(ST) {
  using namespace TargetOpcode;
  const LLT Ptr = LLT::pointer(0, 32);
  const LLT s8 = LLT::scalar(8);
  const LLT s16 = LLT::scalar(16);
  const LLT s32 = LLT::scalar(32);

  // Constants
  getActionDefinitionsBuilder({G_CONSTANT, G_IMPLICIT_DEF})
      .legalFor({Ptr, s16, s32})
      .clampScalar(0, s16, s32)
      .widenScalarToNextPow2(0)
      .scalarize(0);

  getActionDefinitionsBuilder({G_LOAD, G_SEXTLOAD, G_ZEXTLOAD, G_STORE})
      .legalForTypesWithMemDesc({{s8, Ptr, s8, 8},
                                 {s16, Ptr, s8, 8}, // anyext/truncstore
                                 {s16, Ptr, s16, 8},
                                 {s32, Ptr, s32, 8}})
      .clampScalar(0, s8, s32)
      .lowerIf([=](const LegalityQuery &Query) {
        return Query.Types[0].isScalar() &&
               Query.Types[0] != Query.MMODescrs[0].MemoryTy;
      })
      .legalIf([=](const LegalityQuery &Query) {
        TypeSize Size = Query.Types[0].getSizeInBits();
        return Size == 8 || Size == 16 || Size == 32;
      })
      .scalarize(0)
      .lower();

  // Pointer-handling.
  getActionDefinitionsBuilder(G_FRAME_INDEX).legalFor({Ptr});
  getActionDefinitionsBuilder(G_PTR_ADD).legalFor({{Ptr, s32}});

  // Arithmetic.
  getActionDefinitionsBuilder(
      {G_ADD, G_AND, G_SUB, G_MUL, G_SDIV, G_UDIV, G_SHL, G_OR})
      .legalFor({s16, s32})
      .clampScalar(0, s16, s32)
      .scalarize(0);

  // Merge/Unmerge
  for (unsigned Op : {G_MERGE_VALUES, G_UNMERGE_VALUES, G_BUILD_VECTOR}) {
    unsigned BigTyIdx = Op == G_UNMERGE_VALUES ? 1 : 0;
    unsigned LitTyIdx = Op == G_UNMERGE_VALUES ? 0 : 1;
    getActionDefinitionsBuilder(Op).legalIf([=](const LegalityQuery &Q) {
      return Q.Types[BigTyIdx].getSizeInBits() == 64 &&
             Q.Types[LitTyIdx].getSizeInBits() == 32;
    });
  }
  getActionDefinitionsBuilder(G_INSERT_VECTOR_ELT).lower();

  getLegacyLegalizerInfo().computeTables();
}
