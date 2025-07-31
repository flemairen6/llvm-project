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

// TODO move in MC
#define GET_INSTRINFO_MC_DESC

#define GET_INSTRINFO_CTOR_DTOR
#include "RH850GenInstrInfo.inc"

using namespace llvm;

RH850InstrInfo::RH850InstrInfo() : RH850GenInstrInfo() {}
