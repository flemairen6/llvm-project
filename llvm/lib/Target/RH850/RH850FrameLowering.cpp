//===-- RH850FrameLowering.cpp - RH850 Frame Information ----*- C++ -----*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
///
/// \file
/// This file contains the RH850 implementation of TargetFrameLowering class.
///
//===----------------------------------------------------------------------===//

#include "RH850FrameLowering.h"

#include "MCTargetDesc/RH850MCTargetDesc.h"
#include "RH850InstrInfo.h"
#include "RH850Subtarget.h"

#include "llvm/ADT/SmallSet.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/CodeGen/MachineFunction.h"
#include "llvm/CodeGen/MachineRegisterInfo.h"
#include "llvm/Target/TargetMachine.h"

using namespace llvm;

#define DEBUG_TYPE "rh850-frame-lower"

bool RH850FrameLowering::hasFPImpl(const MachineFunction &MF) const {
  const MachineFrameInfo &MFI = MF.getFrameInfo();

  return MF.getTarget().Options.DisableFramePointerElim(MF) ||
         MFI.hasVarSizedObjects() || MFI.isFrameAddressTaken();
}

void RH850FrameLowering::emitPrologue(MachineFunction &MF,
                                      MachineBasicBlock &MBB) const {
  LLVM_DEBUG(dbgs() << "Emit Prologue: " << MF.getName() << "\n");
  MachineFrameInfo &MFI = MF.getFrameInfo();

  // Get the number of bytes to allocate from the FrameInfo.
  int NumBytes = -MFI.getStackSize();

  if (NumBytes > 0) {
    const TargetInstrInfo *TII = MF.getSubtarget().getInstrInfo();
    BuildMI(MBB, MBB.begin(), DebugLoc(), TII->get(RH850::MovEA), RH850::R3)
        .addImm(NumBytes)
        .addReg(RH850::R3)
        .setMIFlag(MachineInstr::FrameSetup);
  }
}
void RH850FrameLowering::emitEpilogue(MachineFunction &MF,
                                      MachineBasicBlock &MBB) const {

  LLVM_DEBUG(dbgs() << "Emit Epilogue: " << MF.getName() << "\n");
  MachineFrameInfo &MFI = MF.getFrameInfo();

  // Get the number of bytes to allocate from the FrameInfo.
  unsigned NumBytes = MFI.getStackSize();

  if (NumBytes > 0) {
    const TargetInstrInfo *TII = MF.getSubtarget().getInstrInfo();
    BuildMI(MBB, MBB.begin(), DebugLoc(), TII->get(RH850::MovEA), RH850::R3)
        .addImm(NumBytes)
        .addReg(RH850::R3)
        .setMIFlag(MachineInstr::FrameDestroy);
  }
}

MachineBasicBlock::iterator RH850FrameLowering::eliminateCallFramePseudoInstr(
    MachineFunction &MF, MachineBasicBlock &MBB,
    MachineBasicBlock::iterator MI) const {
    return MBB.erase(MI);
}
