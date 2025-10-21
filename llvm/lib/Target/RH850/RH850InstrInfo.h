//===-- RH850InstrInfo.h - RH850 Instruction Information -------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// RH850 implementation TargetInstrInfo.
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_RH850_RH850INSTRINFO_H
#define LLVM_LIB_TARGET_RH850_RH850INSTRINFO_H

#include "RH850RegisterInfo.h"
#include "llvm/CodeGen/TargetInstrInfo.h"

#define GET_INSTRINFO_HEADER
#include "RH850GenInstrInfo.inc"

namespace llvm {

class RH850Subtarget;

class RH850InstrInfo : public RH850GenInstrInfo {
  const RH850RegisterInfo RI;

public:
  RH850InstrInfo(const RH850Subtarget &STI);
  const RH850RegisterInfo &getRegisterInfo() const { return RI; }

  void storeRegToStackSlot(
      MachineBasicBlock &MBB, MachineBasicBlock::iterator MI, Register SrcReg,
      bool IsKill, int FrameIndex, const TargetRegisterClass *RC,
      const TargetRegisterInfo *TRI, Register VReg,
      MachineInstr::MIFlag Flags = MachineInstr::NoFlags) const override;

  void loadRegFromStackSlot(
      MachineBasicBlock &MBB, MachineBasicBlock::iterator MI, Register DestReg,
      int FrameIndex, const TargetRegisterClass *RC,
      const TargetRegisterInfo *TRI, Register VReg,
      MachineInstr::MIFlag Flags = MachineInstr::NoFlags) const override;

  /// Callback to materialize a register-to-regiter copy before \p MI in
  /// \p MBB. The copy to materialize is DestReg = COPY SrcReg. The opcode
  /// of the COPY needs to be the actual target-specific opcode.
  void copyPhysReg(MachineBasicBlock &MBB, MachineBasicBlock::iterator MI,
                   const DebugLoc &DL, Register DestReg, Register SrcReg,
                   bool KillSrc, bool RenamableDest,
                   bool RenamableSrc) const override;
};

} // namespace llvm

#endif // LLVM_LIB_TARGET_RH850_RH850INSTRINFO_H
