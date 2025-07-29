//===-- RH850RegisterInfo.cpp - RH850 Register Information -----*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// RH850 implementation of TargetRegisterInfo.
//
//===----------------------------------------------------------------------===//

#include "RH850RegisterInfo.h"
#include "RH850.h"
#include "RH850Subtarget.h"

#include "llvm/ADT/BitVector.h"
#include "llvm/CodeGen/MachineFunction.h"
#include "llvm/CodeGen/Register.h"
#include "llvm/MC/MCRegister.h"

#define GET_REGINFO_TARGET_DESC
#include "RH850GenRegisterInfo.inc"

#include <array>

using namespace llvm;

RH850RegisterInfo::RH850RegisterInfo() : RH850GenRegisterInfo(RH850::R3) {}

const MCPhysReg *
RH850RegisterInfo::getCalleeSavedRegs(const MachineFunction *MF) const {
  static const std::array<MCPhysReg, 13> CalleeSaved{
      RH850::R20, RH850::R21, RH850::R22, RH850::R23, RH850::R24,
      RH850::R25, RH850::R26, RH850::R27, RH850::R28, RH850::R29,
      RH850::R30, RH850::R31, 0};
  return CalleeSaved.data();
}

BitVector RH850RegisterInfo::getReservedRegs(const MachineFunction &MF) const {
  constexpr uint32_t ReservedMask{RH850::R0 | RH850::R3 | RH850::R30};
  BitVector Result;
  Result.setBitsInMask(&ReservedMask, 1);
  return Result;
}

Register RH850RegisterInfo::getFrameRegister(const MachineFunction &MF) const {
  llvm_unreachable("getFrameRegister not yet implemented!");
}

bool RH850RegisterInfo::eliminateFrameIndex(llvm::MachineBasicBlock::iterator,
                                            int, unsigned int,
                                            llvm::RegScavenger *) const {

  llvm_unreachable("eliminateFrameIndex not yet implemented!");
}
