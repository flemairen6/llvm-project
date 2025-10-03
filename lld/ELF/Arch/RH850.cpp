//===- RH850.cpp --------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "Relocations.h"
#include "Symbols.h"
#include "Target.h"
#include "llvm/BinaryFormat/ELF.h"

using namespace lld;
using namespace lld::elf;
using namespace llvm;

namespace {
class RH850 : public TargetInfo {
public:
  RH850(Ctx &);
  RelExpr getRelExpr(RelType type, const Symbol &s,
                     const uint8_t *loc) const override;
  void relocate(uint8_t *loc, const Relocation &rel,
                uint64_t val) const override;
};
} // namespace

RH850::RH850(Ctx &ctx) : TargetInfo(ctx) {}

RelExpr RH850::getRelExpr(RelType type, const Symbol &s,
                          const uint8_t *loc) const {
  switch (type) {
    case ELF::R_RH850_32_PCREL:
    case ELF::R_RH850_23_PCREL:
    case ELF::R_RH850_22_PCREL:
    case ELF::R_RH850_16_PCREL:
      return R_PC;
    default:
      return lld::elf::R_ABS;
  }
}

void RH850::relocate(uint8_t *loc, const Relocation &rel,
                uint64_t val) const {}

void elf::setRH850TargetInfo(Ctx &ctx) { ctx.target.reset(new RH850(ctx)); }
