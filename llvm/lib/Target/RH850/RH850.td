//===--- RH850.td - Describe the RH850 Target Machine ------*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

include "llvm/Target/Target.td"

include "RH850RegisterInfo.td"
include "RH850InstrInfo.td"
include "RH850CallingConv.td"
include "GISel/RH850RegisterBanks.td"

def RH850InstrInfo : InstrInfo;

class Proc<string Name, list<SubtargetFeature> Features>
 : Processor<Name, NoItineraries, Features>;

def : Proc<"generic", []>;

def RH850InstPrinter : AsmWriter {
  string AsmWriterClassName  = "InstPrinter";
  bit isMCAsmWriter = 1;
}

def RH850 : Target {
  let InstructionSet = RH850InstrInfo;
  let AssemblyWriters = [RH850InstPrinter];
}
