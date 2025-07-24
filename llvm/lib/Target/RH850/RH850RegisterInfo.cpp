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
#include "llvm/ADT/BitVector.h"
#include "llvm/CodeGen/MachineFunction.h"
#include "llvm/CodeGen/TargetSubtargetInfo.h"
#include "llvm/Support/ErrorHandling.h"

#define GET_REGINFO_TARGET_DESC
#include "RH850GenRegisterInfo.inc"
using namespace llvm;

const MCPhysReg *
RH850RegisterInfo::getCalleeSavedRegs(const MachineFunction *MF) const {
  llvm_unreachable("getCalleeSavedRegs not yet implemented!");
}

BitVector RH850RegisterInfo::getReservedRegs(const MachineFunction &MF) const {
  llvm_unreachable("getReservedRegs not yet implemented!");
}

bool RH850RegisterInfo::eliminateFrameIndex(MachineBasicBlock::iterator MI,
                                            int SPAdj, unsigned FIOperandNum,
                                            RegScavenger *RS) const {
  llvm_unreachable("eliminateFrameIndex not yet implemented!");
}

Register RH850RegisterInfo::getFrameRegister(const MachineFunction &MF) const {
  llvm_unreachable("getFrameRegister not yet implemented!");
}
