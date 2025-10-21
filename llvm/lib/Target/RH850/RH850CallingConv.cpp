//=== RH850CallingConvention.cpp - RH850 CC impl ----------------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file contains the table-generated and custom routines for the RH850
// Calling Convention.
//
//===----------------------------------------------------------------------===//

#include "RH850CallingConv.h"
#include "MCTargetDesc/RH850MCTargetDesc.h" // For RH850 reg enums.
using namespace llvm;

// TableGen provides definitions of the calling convention analysis entry
// points.
#include "RH850GenCallingConv.inc"
