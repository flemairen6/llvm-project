//===-- RH850MCTargetDesc.h - RH850 Target Descriptions ---------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file provides RH850 specific target descriptions.
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_RH850_MCTARGETDESC_RH850MCTARGETDESC_H
#define LLVM_LIB_TARGET_RH850_MCTARGETDESC_RH850MCTARGETDESC_H

#include "llvm/MC/MCInstrInfo.h"
#include "llvm/Support/DataTypes.h"
#include <cassert>
#include <cstdint>
#include <memory>

// Defines symbolic names for RH850 registers.  This defines a mapping from
// register name to register number.
#define GET_REGINFO_ENUM
#include "RH850GenRegisterInfo.inc"

// Defines symbolic names for the RH850 instructions.
#define GET_INSTRINFO_ENUM
#define GET_INSTRINFO_MC_HELPER_DECLS
#include "RH850GenInstrInfo.inc"

#define GET_SUBTARGETINFO_ENUM
#include "RH850GenSubtargetInfo.inc"

#include <algorithm>
#include <array>

namespace llvm {
class MCAsmBackend;
class MCContext;
class MCCodeEmitter;
class MCInstrInfo;
class MCObjectTargetWriter;
class MCTargetOptions;
class Target;


MCCodeEmitter *createRH850MCCodeEmitter(const MCInstrInfo &MCII,
                                        MCContext &Ctx);

MCAsmBackend *createRH850AsmBackend(const Target &T, const MCSubtargetInfo &STI,
                                    const MCRegisterInfo &MRI,
                                    const MCTargetOptions &Options);

std::unique_ptr<MCObjectTargetWriter>
createRH850ELFObjectWriter();
namespace RH850 {
inline unsigned getIDFromRegister(unsigned Reg) {
  assert(Reg & (1U << 31));
  return Reg & ~(1U << 31);
}

/// Register Lists for dispose and prepare operations.
///
/// Represent a combinmation of registers from 20 to 31 using
/// set bits to represent registers to restore / save.
///
/// register index are the following:
///
/// Bit pos: 11 10 09 08 07 06 05 04 03 02 01 00
/// Reg idx: 30 24 25 26 27 20 21 22 23 28 29 31
class RegList {
private:
  using reg_id_t = unsigned;

public:
  static constexpr bool isValidValue(int64_t Candidate) {
    return Candidate < (1 << 12) && Candidate >= 0;
  }

  RegList(uint32_t Flag = 0) : Flag{Flag} {}

  void setRegister(reg_id_t toSet) { Flag |= getFlagFor(toSet); }

  bool isSet(reg_id_t reg) const { return Flag & getFlagFor(reg); }

  static constexpr bool isValidRegID(reg_id_t reg) {
    return reg <= MaxRegIdx && reg >= MinRegIdx;
  }

  uint32_t getFlag() const { return Flag; }

private:
  static constexpr uint32_t getFlagFor(reg_id_t reg) {
    return 1 << RegToBit[mapToIdx(reg)];
  }
  static constexpr std::array<reg_id_t, 12> BitToReg{
      RH850::R31, RH850::R29, RH850::R28, RH850::R23, RH850::R22, RH850::R21,
      RH850::R20, RH850::R27, RH850::R26, RH850::R25, RH850::R24, RH850::R30};

  static constexpr auto MinRegIdx =
      *std::min_element(begin(BitToReg), end(BitToReg));
  static constexpr auto MaxRegIdx =
      *std::max_element(begin(BitToReg), end(BitToReg));
  // If at some point these register encoding are no longer contiguous this
  // class will not work
  static_assert(12 == MaxRegIdx - MinRegIdx + 1);

  static constexpr reg_id_t mapToIdx(reg_id_t realIdx) {
    return realIdx - MinRegIdx;
  }

  static constexpr std::array<uint8_t, 12> RegToBit = []() constexpr {
    std::array<uint8_t, 12> res{};
    for (auto i = 0; i < 12; ++i) {
      auto regAtIdx = BitToReg[i];
      res[regAtIdx - MinRegIdx] = i;
    }
    return res;
  }
  ();

  uint32_t Flag;
};

///
/// Store a width and position of a range, for the Bins instruction.
///
class PosWidthOp {
private:
  static constexpr uint8_t MSBPosLowBitsShift = 6;
  static constexpr uint8_t LSBPosLowBitsShift = 2;
  PosWidthOp():Flag(0){}
public:
  static constexpr bool isValid(int64_t Pos, int64_t Width) {
    return Pos < 32 && Width > 0 && (Pos + Width - 1) < 32;
  }

  static constexpr bool isValidFlag(uint32_t Flag) {
    return !(Flag & ~uint32_t{(1 << 10) - 1}) && (Flag & 3) != 3;
  }

  static PosWidthOp FromFlag(uint32_t Flag) {
    assert(isValidFlag(Flag));
    PosWidthOp Res{};
    Res.Flag = Flag;
    return Res;
  }

  PosWidthOp(int64_t Pos, int64_t Width) : Flag{0} {
    assert(isValid(Pos, Width));
    uint32_t MSBPos = Pos + Width - 1;
    Flag |= (MSBPos & 0xF) << MSBPosLowBitsShift;
    Flag |= (Pos & 0xF) << LSBPosLowBitsShift;
    uint8_t MSBEncoding;
    if (MSBPos >= 16) {
      MSBEncoding = Pos >= 16 ? 0 : 1;
    } else {
      MSBEncoding = 2;
    }
    Flag |= MSBEncoding;
  }

  inline uint8_t getMSBPos() const {
    return (Flag >> MSBPosLowBitsShift) | 16 * (!(Flag & 2));
  }

  inline uint8_t getLSBPos() const {
    return ((Flag >> LSBPosLowBitsShift) & 0XF)  | 16 * ((Flag & 3) == 0);
  }

  inline uint8_t getWidth() const {
    return getMSBPos() - getLSBPos() + 1;
  }

  inline uint16_t getFlag() const {
    return Flag;
  }
private:
uint16_t Flag;
};

} // namespace RH850
} // namespace llvm

#endif // LLVM_LIB_TARGET_RH850_MCTARGETDESC_RH850MCTARGETDESC_H
