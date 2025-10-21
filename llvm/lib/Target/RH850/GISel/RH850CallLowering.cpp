//===-- RH850CallLowering.cpp - Call lowering --------------------*- C++-*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
/// \file
/// This file implements the lowering of LLVM calls to machine code calls for
/// GlobalISel.
//
//===----------------------------------------------------------------------===//

#include "RH850CallLowering.h"
#include "RH850CallingConv.h"
#include "MCTargetDesc/RH850MCTargetDesc.h"
#include "RH850ISelLowering.h"
#include "RH850InstrInfo.h"
#include "RH850Subtarget.h"
#include "RH850TargetMachine.h"
#include "llvm/CodeGen/Analysis.h"
#include "llvm/CodeGen/CallingConvLower.h"
#include "llvm/CodeGen/FunctionLoweringInfo.h"
#include "llvm/CodeGen/GlobalISel/CallLowering.h"
#include "llvm/CodeGen/GlobalISel/MachineIRBuilder.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/CodeGen/TargetCallingConv.h"
#include "llvm/CodeGen/TargetLowering.h"
#include "llvm/Support/InstructionCost.h"

using namespace llvm;

RH850CallLowering::RH850CallLowering(const RH850TargetLowering &TLI)
    : CallLowering(&TLI) {}

namespace {
struct RH850IncomingValueAssigner : public CallLowering::IncomingValueAssigner {
  using CallLowering::IncomingValueAssigner::IncomingValueAssigner;
  bool assignArg(unsigned ValNo, EVT OrigVT, MVT ValVT, MVT LocVT,
                 CCValAssign::LocInfo LocInfo,
                 const CallLowering::ArgInfo &Info, ISD::ArgFlagsTy Flags,
                 CCState &State) override {
    bool Res = AssignFn(ValNo, ValVT, LocVT, LocInfo, Flags, Info.Ty, State);
    StackSize = State.getStackSize();
    return Res;
  }
};

struct RH850IncomingArgHandler : public CallLowering::IncomingValueHandler {
  using CallLowering::IncomingValueHandler::IncomingValueHandler;

  void assignValueToReg(Register ValVReg, Register PhysReg,
                        const CCValAssign &VA) override {
    markPhysRegUsed(PhysReg);
    IncomingValueHandler::assignValueToReg(ValVReg, PhysReg, VA);
  }

  void assignValueToAddress(Register ValVReg, Register Addr, LLT MemTy,
                            const MachinePointerInfo &MPO,
                            const CCValAssign &VA) override {
    MachineFunction &MF = MIRBuilder.getMF();
    LLT ValTy(VA.getValVT());
    LLT LocTy(VA.getLocVT());
    assert(ValTy == LocTy && "extensions not implemented");
    auto *MMO = MF.getMachineMemOperand(
        MPO, MachineMemOperand::MOLoad | MachineMemOperand::MOInvariant, MemTy,
        inferAlignFromPtrInfo(MF, MPO));
    MIRBuilder.buildLoad(ValVReg, Addr, *MMO);
  }

  Register getStackAddress(uint64_t MemSize, int64_t Offset,
                           MachinePointerInfo &MPO,
                           ISD::ArgFlagsTy Flags) override {
    auto &MFI = MIRBuilder.getMF().getFrameInfo();
    const bool IsImmutable = !Flags.isByVal();
    int FI = MFI.CreateFixedObject(MemSize, Offset, IsImmutable);
    MPO = MachinePointerInfo::getFixedStack(MIRBuilder.getMF(), FI);

    // Build Frame Index
    MachineInstrBuilder AddrReg =
        MIRBuilder.buildFrameIndex(LLT::pointer(0, 32), FI);
    return AddrReg.getReg(0);
  }
  virtual void markPhysRegUsed(MCRegister PhysReg) = 0;
};

struct RH850FormalArgHandler : RH850IncomingArgHandler {
  using RH850IncomingArgHandler::RH850IncomingArgHandler;
  void markPhysRegUsed(MCRegister PhysReg) override {
    MIRBuilder.getMRI()->addLiveIn(PhysReg);
    MIRBuilder.getMBB().addLiveIn(PhysReg);
  }
};

struct RH850CallReturnHandler : public RH850IncomingArgHandler {
  RH850CallReturnHandler(MachineIRBuilder &MIRBuilder, MachineRegisterInfo &MRI,
                         MachineInstrBuilder MIB)
      : RH850IncomingArgHandler(MIRBuilder, MRI), MIB(MIB) {}

  void markPhysRegUsed(MCRegister PhysReg) override {
    MIB.addDef(PhysReg, RegState::Implicit);
  }

  MachineInstrBuilder MIB;
};
struct RH850OutgoingValueAssigner : public CallLowering::OutgoingValueAssigner {
  using CallLowering::OutgoingValueAssigner::OutgoingValueAssigner;

  bool assignArg(unsigned ValNo, EVT OrigVT, MVT ValVT, MVT LocVT,
                 CCValAssign::LocInfo LocInfo,
                 const CallLowering::ArgInfo &Info, ISD::ArgFlagsTy Flags,
                 CCState &State) override {
    if (State.isVarArg() || Flags.isByVal())
      return false;

    bool Res = AssignFn(ValNo, ValVT, LocVT, LocInfo, Flags, Info.Ty, State);
    StackSize = State.getStackSize();
    return Res;
  }
};

struct RH850OutgoingArgHandler : public CallLowering::OutgoingValueHandler {
  RH850OutgoingArgHandler(MachineIRBuilder &MIRBuilder,
                          MachineRegisterInfo &MRI, MachineInstrBuilder MIB)
      : OutgoingValueHandler(MIRBuilder, MRI), MIB(MIB) {}

  Register getStackAddress(uint64_t Size, int64_t Offset,
                           MachinePointerInfo &MPO,
                           ISD::ArgFlagsTy Flags) override {
    MachineFunction &MF = MIRBuilder.getMF();
    LLT Ptr = LLT::pointer(0, 32);
    LLT Scalar = LLT::scalar(32);

    if (!SPReg)
      SPReg = MIRBuilder.buildCopy(Ptr, Register(RH850::R3)).getReg(0);

    auto OffsetReg = MIRBuilder.buildConstant(Scalar, Offset);

    auto AddrReg = MIRBuilder.buildPtrAdd(Ptr, SPReg, OffsetReg);

    MPO = MachinePointerInfo::getStack(MF, Offset);
    return AddrReg.getReg(0);
  }

  void assignValueToReg(Register ValVReg, Register PhysReg,
                        const CCValAssign &VA) override {
    // Attach the phys reg on the instruction itself (call or return
    // instruction).
    MIB.addUse(PhysReg, RegState::Implicit);
    assert(VA.getLocInfo() == CCValAssign::Full && "Extension not supported");
    // Assign the value to the phys reg.
    MIRBuilder.buildCopy(PhysReg, ValVReg);
  }

  void assignValueToAddress(Register ValVReg, Register Addr, LLT MemTy,
                            const MachinePointerInfo &MPO,
                            const CCValAssign &VA) override {
    MachineFunction &MF = MIRBuilder.getMF();
    auto MMO = MF.getMachineMemOperand(MPO, MachineMemOperand::MOStore, MemTy,
                                       inferAlignFromPtrInfo(MF, MPO));
    MIRBuilder.buildStore(ValVReg, Addr, *MMO);
  }

  // Builder that points on the outgoing instructions (call or return).
  MachineInstrBuilder MIB;

  // Cache the SP register vreg if we need it more than once in this call site.
  Register SPReg;
};

} // anonymous namespace

bool RH850CallLowering::lowerFormalArguments(MachineIRBuilder &MIRBuilder,
                                             const Function &F,
                                             ArrayRef<ArrayRef<Register>> VRegs,
                                             FunctionLoweringInfo &FLI) const {
  MachineFunction &MF = MIRBuilder.getMF();
  MachineBasicBlock &MBB = MIRBuilder.getMBB();
  MachineRegisterInfo &MRI = MF.getRegInfo();
  auto &DL = F.getDataLayout();

  if (F.isVarArg())
    return false;

  SmallVector<ArgInfo, 8> SplitArgs;

  // Insert the hidden sret parameter if the return value won't fit in the
  // return registers.
  if (!FLI.CanLowerReturn)
    insertSRetIncomingArgument(F, SplitArgs, FLI.DemoteRegister, MRI, DL);

  unsigned i = 0;
  for (auto &Arg : F.args()) {
    if (DL.getTypeStoreSize(Arg.getType()).isZero())
      continue;

    ArgInfo OrigArg{VRegs[i], Arg, i};
    setArgFlags(OrigArg, i + AttributeList::FirstArgIndex, DL, F);
    splitToValueTypes(OrigArg, SplitArgs, DL, F.getCallingConv());
    ++i;
  }
  if (!MBB.empty())
    MIRBuilder.setInstr(*MBB.begin());
  CCAssignFn *AssignFn = CC_RH850_Common;
  RH850IncomingValueAssigner Assigner(AssignFn, AssignFn);
  RH850FormalArgHandler Handler(MIRBuilder, MRI);
  SmallVector<CCValAssign, 16> ArgLocs;
  CCState CCInfo(F.getCallingConv(), F.isVarArg(), MF, ArgLocs, F.getContext());
  if (!determineAndHandleAssignments(Handler, Assigner, SplitArgs, MIRBuilder,
                                     F.getCallingConv(), F.isVarArg()))
    return false;
  MIRBuilder.setMBB(MBB);
  return true;
}

bool RH850CallLowering::canLowerReturn(MachineFunction &MF,
                                       CallingConv::ID CallConv,
                                       SmallVectorImpl<BaseArgInfo> &Outs,
                                       bool IsVarArg) const {
  SmallVector<CCValAssign, 16> ArgLocs;
  CCState CCInfo(CallConv, IsVarArg, MF, ArgLocs,
                 MF.getFunction().getContext());

  return !IsVarArg && checkReturn(CCInfo, Outs, RetCC_RH850_Common);
}

bool RH850CallLowering::lowerReturn(MachineIRBuilder &MIRBuilder,
                                    const Value *Val, ArrayRef<Register> VRegs,
                                    FunctionLoweringInfo &FLI) const {
  // The implicit use of LR is already part of the instruction description,
  // hence we do not have to add it.
  auto MIB = MIRBuilder.buildInstrNoInsert(RH850::DisposeReg)
                 .addImm(0)
                 .addImm(0)
                 .addReg(RH850::R31);
  assert(((Val && !VRegs.empty()) || (!Val && VRegs.empty())) &&
         "Return value without a vreg");

  if (!FLI.CanLowerReturn) {
    insertSRetStores(MIRBuilder, Val->getType(), VRegs, FLI.DemoteRegister);
  } else if (!VRegs.empty()) {
    MachineFunction &MF = MIRBuilder.getMF();
    const DataLayout &DL = MF.getDataLayout();
    const Function &F = MF.getFunction();
    CallingConv::ID CC = F.getCallingConv();

    ArgInfo OrigRetInfo(VRegs, Val->getType(), 0);
    setArgFlags(OrigRetInfo, AttributeList::ReturnIndex, DL, F);

    SmallVector<ArgInfo, 4> SplitRetInfos;
    splitToValueTypes(OrigRetInfo, SplitRetInfos, DL, CC);

    RH850OutgoingValueAssigner Assigner(RetCC_RH850_Common, RetCC_RH850_Common);
    RH850OutgoingArgHandler Handler(MIRBuilder, MF.getRegInfo(), MIB);
    if (!determineAndHandleAssignments(Handler, Assigner, SplitRetInfos,
                                       MIRBuilder, CC, F.isVarArg()))
      return false;
  }

  MIRBuilder.insertInstr(MIB);
  return true;
}

bool RH850CallLowering::lowerCall(MachineIRBuilder &MIRBuilder,
                                  CallLoweringInfo &Info) const {
  MachineFunction &MF = MIRBuilder.getMF();
  const Function &F = MF.getFunction();
  MachineRegisterInfo &MRI = MF.getRegInfo();
  auto &DL = F.getDataLayout();
  const RH850Subtarget &Subtarget = MF.getSubtarget<RH850Subtarget>();

  SmallVector<ArgInfo, 8> OutArgs;
  for (auto &OrigArg : Info.OrigArgs)
    splitToValueTypes(OrigArg, OutArgs, DL, Info.CallConv);

  SmallVector<ArgInfo, 8> InArgs;
  if (!Info.OrigRet.Ty->isVoidTy())
    splitToValueTypes(Info.OrigRet, InArgs, DL, Info.CallConv);

  CCAssignFn *AssignFnFixed;
  CCAssignFn *AssignFnVarArg;
  AssignFnFixed = AssignFnVarArg = CC_RH850_Common;

  MachineInstrBuilder CallSeqStart;
  CallSeqStart = MIRBuilder.buildInstr(RH850::ADJCALLSTACKDOWN);

  // We don't support indirect calls.
  if (!Info.Callee.isGlobal())
    return false;

  // We don't support indirect calls.
  if (!Info.Callee.isGlobal())
    return false;

  auto MIB = MIRBuilder.buildInstrNoInsert(RH850::CALL);
  MIB->addOperand(MF, Info.Callee);

  // Tell the call which registers are clobbered.
  const auto &TRI = *Subtarget.getRegisterInfo();

  RH850OutgoingValueAssigner Assigner(AssignFnFixed, AssignFnVarArg);
  // Do the actual argument marshalling.
  RH850OutgoingArgHandler Handler(MIRBuilder, MRI, MIB);
  if (!determineAndHandleAssignments(Handler, Assigner, OutArgs, MIRBuilder,
                                     Info.CallConv, Info.IsVarArg))
    return false;

  const uint32_t *Mask = TRI.getCallPreservedMask(MF, Info.CallConv);

  MIB.addRegMask(Mask);

  // Now we can add the actual call instruction to the correct basic block.
  MIRBuilder.insertInstr(MIB);

  CallSeqStart.addImm(Assigner.StackSize).addImm(0);
  MIRBuilder.buildInstr(RH850::ADJCALLSTACKUP)
      .addImm(Assigner.StackSize)
      .addImm(0);

  if (!Info.CanLowerReturn)
    return false;

  // Finally we can copy the returned value back into its virtual-register. In
  // symmetry with the arguments, the physical register must be an
  // implicit-define of the call instruction.
  if (Info.OrigRet.Ty->isVoidTy())
    return true;

  RH850CallReturnHandler CallRetHandler(MIRBuilder, MRI, MIB);
  if (!OutArgs.empty() && OutArgs[0].Flags[0].isReturned())
    return false;

  RH850OutgoingValueAssigner OutValAssigner(RetCC_RH850_Common,
                                            RetCC_RH850_Common);
  return determineAndHandleAssignments(CallRetHandler, OutValAssigner, InArgs,
                                       MIRBuilder, Info.CallConv, Info.IsVarArg,
                                       std::nullopt);
}
