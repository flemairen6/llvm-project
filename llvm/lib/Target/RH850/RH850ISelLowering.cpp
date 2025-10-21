//===-- RH850ISelLowering.cpp - RH850 DAG Lowering Impl ---------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
///
/// \file
/// This file defines the interfaces that RH850 uses to lower LLVM code into a
/// selection DAG.
///
//===----------------------------------------------------------------------===//

#include "RH850ISelLowering.h"
#include "RH850RegisterInfo.h"
#include "RH850Subtarget.h"
#include "RH850TargetMachine.h"

using namespace llvm;

RH850TargetLowering::RH850TargetLowering(const RH850TargetMachine &TM,
                                         const RH850Subtarget &STI)
    : TargetLowering(TM) {
  addRegisterClass(MVT::i32, &RH850::I32DestRegClass);
  computeRegisterProperties(STI.getRegisterInfo());
}
