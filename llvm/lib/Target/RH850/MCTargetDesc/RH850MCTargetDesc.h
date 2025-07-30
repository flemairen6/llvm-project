//===-- RH850MCTargetDesc.h - SPIR-V Target Descriptions --------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file provides SPIR-V specific target descriptions.
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_RH850_MCTARGETDESC_RH850MCTARGETDESC_H
#define LLVM_LIB_TARGET_RH850_MCTARGETDESC_RH850MCTARGETDESC_H

#include "llvm/MC/MCCodeEmitter.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/Support/DataTypes.h"
#include <cassert>
#include <memory>


// Defines symbolic names for SPIR-V registers.  This defines a mapping from
// register name to register number.
#define GET_REGINFO_ENUM
#include "RH850GenRegisterInfo.inc"

// Defines symbolic names for the SPIR-V instructions.
#define GET_INSTRINFO_ENUM
#define GET_INSTRINFO_MC_HELPER_DECLS
#include "RH850GenInstrInfo.inc"

#define GET_SUBTARGETINFO_ENUM
#include "RH850GenSubtargetInfo.inc"

namespace llvm {
class MCCodeEmitter;
class MCInstrInfo;
class MCContext;

MCCodeEmitter *createRH850MCCodeEmitter(const MCInstrInfo &MCII,
                                        MCContext &Ctx);
namespace RH850 {
inline unsigned getIDFromRegister(unsigned Reg) {
  assert(Reg & (1U << 31));
  return Reg & ~(1U << 31);
}
} // namespace RH850
} // namespace llvm

#endif // LLVM_LIB_TARGET_RH850_MCTARGETDESC_RH850MCTARGETDESC_H
