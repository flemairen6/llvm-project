//===-- RH850AsmBackend.cpp - RH850 Assembler Backend ----------*- C++ -*--===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "RH850MCTargetDesc.h"
#include "llvm/MC/MCAsmBackend.h"
#include "llvm/MC/MCELFObjectWriter.h"
#include "llvm/MC/MCFixup.h"
#include "llvm/MC/MCFixupKindInfo.h"
#include "llvm/MC/TargetRegistry.h"
#include <memory>

using namespace llvm;

namespace {

class RH850AsmBackend : public MCAsmBackend {
public:
  RH850AsmBackend() : MCAsmBackend(endianness::little) {}

  std::unique_ptr<MCObjectTargetWriter>
  createObjectTargetWriter() const override {
    return createRH850ELFObjectWriter();
  }

  void applyFixup(const MCAssembler &Asm, const MCFixup &Fixup,
                  const MCValue &Target, MutableArrayRef<char> Data,
                  uint64_t Value, bool IsResolved,
                  const MCSubtargetInfo *STI) const override {
    if (!Value)
      return;
    MCFixupKind Kind = Fixup.getKind();
    if (mc::isRelocation(Kind))
      return;
    MCFixupKindInfo Info = getFixupKindInfo(Kind);
    Value <<= Info.TargetOffset;
    unsigned Offset = Fixup.getOffset();
    unsigned NumBytes = alignTo(Info.TargetSize + Info.TargetOffset, 8) / 8;
    assert(Offset + NumBytes <= Data.size() && "Invalid fixup offset!");
    // Emit the fixup
    for (unsigned i = 0; i != NumBytes; ++i)
      Data[Offset + i] |= static_cast<uint8_t>((Value >> (i * 8)) & 0xff);
  };

  unsigned getMinimumNopSize() const override { return 2; }

  bool writeNopData(raw_ostream &OS, uint64_t Count,
                    const MCSubtargetInfo *STI) const override {
    OS.write_zeros(Count);
    return true;
  }
};

} // namespace

MCAsmBackend *llvm::createRH850AsmBackend(const Target &T,
                                          const MCSubtargetInfo &STI,
                                          const MCRegisterInfo &,
                                          const MCTargetOptions &) {
  return new RH850AsmBackend();
}
