//===-- RH850Subtarget.cpp - RH850 Subtarget Information ------*- C++ -*--===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file implements the RH850 specific subclass of TargetSubtargetInfo.
//
//===----------------------------------------------------------------------===//

#include "RH850Subtarget.h"

using namespace llvm;

#define DEBUG_TYPE "RH850-subtarget"

#define GET_SUBTARGETINFO_TARGET_DESC
//#define GET_SUBTARGETINFO_CTOR
#include "RH850GenSubtargetInfo.inc"
