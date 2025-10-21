//===-- RH850MCExpr.h - RH850 specific MC expression classes----*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file describes RH850 specific MCExprs, used for modifiers like
// "%hi" or "%lo" etc.,
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_RH850_MCTARGETDESC_RH850MCEXPR_H
#define LLVM_LIB_TARGET_RH850_MCTARGETDESC_RH850MCEXPR_H

#include "llvm/MC/MCExpr.h"

namespace llvm {

class StringRef;

class RH850MCExpr : public MCTargetExpr {
public:
  enum Specifier : uint8_t {
    VK_None,
    VK_CALL = MCSymbolRefExpr::FirstTargetSpecifier
  };

private:
  const MCExpr *Expr;
  const Specifier specifier;

  explicit RH850MCExpr(const MCExpr *Expr, Specifier S)
      : Expr(Expr), specifier(S) {}

public:
  static const RH850MCExpr *create(const MCExpr *Expr, Specifier S,
                                   MCContext &Ctx);

  Specifier getSpecifier() const { return specifier; }

  const MCExpr *getSubExpr() const { return Expr; }

  void printImpl(raw_ostream &OS, const MCAsmInfo *MAI) const override;
  bool evaluateAsRelocatableImpl(MCValue &Res,
                                 const MCAssembler *Asm) const override;
  void visitUsedExpr(MCStreamer &Streamer) const override;
  MCFragment *findAssociatedFragment() const override {
    return getSubExpr()->findAssociatedFragment();
  }

  static bool classof(const MCExpr *E) {
    return E->getKind() == MCExpr::Target;
  }
};
} // end namespace llvm.

#endif
