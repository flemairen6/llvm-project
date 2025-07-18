//===--- RH850RegisterInfo.td - RH850 Register defs --------*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// TableGen definitions of the RH850 register file.
//
//===----------------------------------------------------------------------===//


let Namespace = "RH850" in {
// FIXME: Replace this with real code for the backend. This just gets the
// thing building.
def PC : Register<"%pc">;
def I32 : RegisterClass<"RH850", [i32], 32, (add PC)>;
}
