//===--- RH850InstrInfo.cpp - RH850 Instruction Information ------*- C++-*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// RH850 implementation of TargetInstrInfo.
//
//===----------------------------------------------------------------------===//

#include "RH850InstrInfo.h"
#include "MCTargetDesc/RH850MCTargetDesc.h"
#include "RH850Subtarget.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/Support/Debug.h"
#include "llvm/Support/ErrorHandling.h"

#define GET_INSTRINFO_MC_DESC

#define GET_INSTRINFO_CTOR_DTOR
#include "RH850GenInstrInfo.inc"

#define DEBUG_TYPE "RH850-instr-info"
using namespace llvm;

RH850InstrInfo::RH850InstrInfo(const RH850Subtarget &STI) : RH850GenInstrInfo(STI, RH850::ADJCALLSTACKDOWN,RH850::ADJCALLSTACKUP) {}

namespace {
unsigned getLoadStoreOpcode(unsigned SpillSize, bool IsLoad) {
  switch (SpillSize) {
  // TODO: Potential optimization - may not be done here
  // Since the "XIV" version of load/store instructions is
  // encoded on 48 bits, check if we need a displacement of 23.
  // If 16 is enough, emit a Load/Store<X>VII instead.
  case 1:
    return IsLoad ? RH850::LdbXIV : RH850::StbXIV;
  case 2:
    return IsLoad ? RH850::LdhXIV : RH850::SthXIV;
  case 4:
    return IsLoad ? RH850::LdwXIV : RH850::StwXIV;
  case 8:
    return IsLoad ? RH850::Lddw : RH850::Stdw;
  default:
    LLVM_DEBUG(dbgs() << "unknown/unsupported spill size of " << SpillSize);
    llvm_unreachable("Unsupported spill size");
  }
}
} // namespace

void RH850InstrInfo::storeRegToStackSlot(MachineBasicBlock &MBB,
                                         MachineBasicBlock::iterator MBBI,
                                         Register SrcReg, bool isKill, int FI,
                                         const TargetRegisterClass *RC,
                                         const TargetRegisterInfo *TRI,
                                         Register VReg,
                                         MachineInstr::MIFlag Flags) const {
  MachineFunction &MF = *MBB.getParent();
  MachineFrameInfo &MFI = MF.getFrameInfo();

  assert(MFI.getObjectSize(FI) >= TRI->getSpillSize(*RC) &&
         "Stack slot is too small to store");

  MachinePointerInfo PtrInfo = MachinePointerInfo::getFixedStack(MF, FI);
  MachineMemOperand *MMO =
      MF.getMachineMemOperand(PtrInfo, MachineMemOperand::MOStore,
                              MFI.getObjectSize(FI), MFI.getObjectAlign(FI));

  unsigned Opc = getLoadStoreOpcode(TRI->getSpillSize(*RC), false);
  MFI.setStackID(FI, TargetStackID::Default);
  BuildMI(MBB, MBBI, DebugLoc(), get(Opc))
      .addReg(SrcReg, getKillRegState(isKill))
      .addFrameIndex(FI)
      .addImm(0)
      .addMemOperand(MMO);
}

void RH850InstrInfo::loadRegFromStackSlot(MachineBasicBlock &MBB,
                                          MachineBasicBlock::iterator MI,
                                          Register DestReg, int FrameIndex,
                                          const TargetRegisterClass *RC,
                                          const TargetRegisterInfo *TRI,
                                          Register VReg,
                                          MachineInstr::MIFlag Flags) const {
  MachineFunction &MF = *MBB.getParent();
  MachineFrameInfo &MFI = MF.getFrameInfo();
  MachinePointerInfo PtrInfo =
      MachinePointerInfo::getFixedStack(MF, FrameIndex);
  MachineMemOperand *MMO = MF.getMachineMemOperand(
      PtrInfo, MachineMemOperand::MOLoad, MFI.getObjectSize(FrameIndex),
      MFI.getObjectAlign(FrameIndex));

  unsigned Opc = getLoadStoreOpcode(TRI->getSpillSize(*RC), true);
  MFI.setStackID(FrameIndex, TargetStackID::Default);
  BuildMI(MBB, MI, DebugLoc(), get(Opc), DestReg)
      .addFrameIndex(FrameIndex)
      .addImm(0)
      .addMemOperand(MMO);
}

void RH850InstrInfo::copyPhysReg(MachineBasicBlock &MBB,
                                 MachineBasicBlock::iterator MI,
                                 const DebugLoc &DL, Register DestReg,
                                 Register SrcReg, bool KillSrc,
                                 bool RenamableDest, bool RenamableSrc) const {
  unsigned Opc = RH850::MovRegReg;
  BuildMI(MBB, MI, MI->getDebugLoc(), get(Opc))
      .addReg(DestReg, RegState::Define | getRenamableRegState(RenamableDest))
      .addReg(SrcReg,
              getKillRegState(KillSrc) | getRenamableRegState(RenamableSrc));
}
