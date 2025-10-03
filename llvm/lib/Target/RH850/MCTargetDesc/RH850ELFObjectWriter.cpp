//===-- RH850ElfObjectWriter.cpp - RH850 ELF Object Writer ----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "RH850MCTargetDesc.h"
#include "llvm/BinaryFormat/ELF.h"
#include "llvm/MC/MCAssembler.h"
#include "llvm/MC/MCELFObjectWriter.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCFixup.h"
#include "llvm/MC/MCFixupKindInfo.h"
#include "llvm/MC/MCSection.h"
#include "llvm/MC/MCValue.h"
#include "llvm/Support/ErrorHandling.h"
#include <cassert>
#include <cstdint>

using namespace llvm;
using namespace llvm::ELF;
namespace {

class RH850ELFObjectWriter : public MCELFObjectTargetWriter {
public:
  RH850ELFObjectWriter()
      : MCELFObjectTargetWriter(false, ELF::ELFOSABI_NONE, ELF::EM_V850, false) {}

  unsigned getRelocType(MCContext &Ctx, const MCValue &Target,
                        const MCFixup &Fixup, bool IsPCRel) const override {
    switch (Fixup.getTargetKind()) {
      default:
        llvm_unreachable("Unhandled fixup type");
      case FK_Data_1:
      case FK_Data_2:
        return R_RH850_16;
      case FK_Data_4:
        return R_RH850_32;
    }
    return 0;
  }
};

} // end anonymous namespace

std::unique_ptr<MCObjectTargetWriter> llvm::createRH850ELFObjectWriter() {
  return std::make_unique<RH850ELFObjectWriter>();
}
