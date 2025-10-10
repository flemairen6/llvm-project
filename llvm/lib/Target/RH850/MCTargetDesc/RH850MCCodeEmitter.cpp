//===-- RH850MCCodeEmitter.cpp - RH850 Assembly Printer --------*- C++ -*--===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file implements the RH850MCCodeEmitter specific MC Code emitter
//
//===----------------------------------------------------------------------===//
#include "MCTargetDesc/RH850MCTargetDesc.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/ADT/bit.h"
#include "llvm/MC/MCCodeEmitter.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCFixup.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/Support/Debug.h"
#include "llvm/Support/Endian.h"
#include "llvm/Support/EndianStream.h"
#include "llvm/Support/ErrorHandling.h"

using namespace llvm;

#define DEBUG_TYPE "rh850-mccodeemitter"

namespace {
class RH850MCCodeEmitter : public MCCodeEmitter {
  MCContext &Ctx;

public:
  RH850MCCodeEmitter(const MCInstrInfo &, MCContext &ctx) : Ctx(ctx) {}
  RH850MCCodeEmitter(const RH850MCCodeEmitter &) = delete;
  void operator=(const RH850MCCodeEmitter &) = delete;
  ~RH850MCCodeEmitter() override = default;
  // getBinaryCodeForInstr - TableGen'erated function for getting the
  // binary encoding for an instruction.
  uint64_t getBinaryCodeForInstr(const MCInst &MI,
                                 SmallVectorImpl<MCFixup> &Fixups,
                                 const MCSubtargetInfo &STI) const;

  void encodeInstruction(const MCInst &MI, SmallVectorImpl<char> &CB,
                         SmallVectorImpl<MCFixup> &Fixups,
                         const MCSubtargetInfo &STI) const override {
    uint64_t Encoding = getBinaryCodeForInstr(MI, Fixups, STI);
    // Opcode is non zero and always in the highest 16 bytes part of the
    // instruction encoding. Check first for 48 bit inst;
    uint64_t Mask = (1 << 16) - 1;
    auto PrintComp = [Mask, Encoding, &CB](int Shift) {
      support::endian::write<uint16_t>(CB, (Encoding >> Shift) & Mask,
                                       llvm::endianness::little);
    };

    bool HasHigherComp{false};
    for (int Shift = 48; Shift >= 0; Shift -= 16) {
      if (HasHigherComp || (Encoding & (Mask << Shift) || (Shift == 0))) {
        HasHigherComp = true;
        PrintComp(Shift);
      }
    }
  }

  unsigned getMachineOpValue(const MCInst &MI, const MCOperand &MO,
                             SmallVectorImpl<MCFixup> &Fixups,
                             const MCSubtargetInfo &STI) const {
    if (MO.isReg())
      return Ctx.getRegisterInfo()->getEncodingValue(MO.getReg());
    if (MO.isImm())
      return static_cast<unsigned>(MO.getImm());
    if (MO.isExpr()) {
      const MCExpr *Expr = MO.getExpr();

      // Absolute address
      int64_t Addr;
      if (Expr->evaluateAsAbsolute(Addr)) {
        return Addr;
      }
      //assert(Expr->getKind() == MCExpr::Target);
      Fixups.push_back(MCFixup::create(0, Expr,
                                       FK_Data_4));
      return 0;
    }
    llvm_unreachable("This part is yet to be implemented.");
  }
};
} // end anonymous namespace

MCCodeEmitter *llvm::createRH850MCCodeEmitter(const MCInstrInfo &II,
                                              MCContext &Ctx) {
  return new RH850MCCodeEmitter(II, Ctx);
}

#include "RH850GenMCCodeEmitter.inc"
