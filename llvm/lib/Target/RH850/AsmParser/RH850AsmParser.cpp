//===-- RH850AsmParser.cpp - Parse RH850 assembly to MCInst instructions --===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/RH850InstPrinter.h"
#include "MCTargetDesc/RH850MCTargetDesc.h"
#include "TargetInfo/RH850TargetInfo.h"

#include "llvm/MC/MCAsmMacro.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCStreamer.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/MCParser/MCAsmParser.h"
#include "llvm/MC/MCParser/MCAsmParserExtension.h"
#include "llvm/MC/MCParser/MCParsedAsmOperand.h"
#include "llvm/MC/MCParser/MCTargetAsmParser.h"
#include "llvm/MC/MCRegister.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/Support/ErrorHandling.h"
#include "llvm/Support/SMLoc.h"

#include <cassert>
#include <variant>

using namespace llvm;

#define DEBUG_TYPE "rh850-asm-parser"

namespace {
class RH850Operand : public MCParsedAsmOperand {
private:
  struct Token {
    std::string value;
  };

  struct Mem {};

  struct Immediate {};

  using content_t = std::variant<MCRegister, Token, Mem, Immediate>;

  content_t OpPayload;

  template <typename CandidateType> inline bool isStoredType() const {
    return std::holds_alternative<CandidateType>(OpPayload);
  }

  SMLoc StartLoc, EndLoc;

  template <typename T>
  static void printPayload(T const &, llvm::raw_ostream &OS) {
    llvm_unreachable("printer not yet implemented");
  }

public:
  MCRegister getReg() const override { return get<MCRegister>(OpPayload); }

  std::string_view getToken() const { return get<Token>(OpPayload).value; }

  RH850Operand(content_t Payload, SMLoc StartLoc, SMLoc EndLoc)
      : MCParsedAsmOperand{}, OpPayload{Payload}, StartLoc{StartLoc},
        EndLoc{EndLoc} {}

  bool isToken() const override { return isStoredType<Token>(); }

  bool isReg() const override { return isStoredType<MCRegister>(); }

  bool isMem() const override { return isStoredType<Mem>(); }

  bool isImm() const override { return isStoredType<Immediate>(); }

  SMLoc getEndLoc() const override { return EndLoc; }

  SMLoc getStartLoc() const override { return StartLoc; }

  void print(llvm::raw_ostream &OS) const override {
    std::visit([&OS](auto const &Payload) { printPayload(Payload, OS); },
               OpPayload);
  }

  // Used by the TableGen Code
  void addRegOperands(MCInst &Inst, unsigned N) const {
    assert(N == 1 && "Invalid number of operands!");
    Inst.addOperand(MCOperand::createReg(getReg()));
  }

  static std::unique_ptr<RH850Operand> createToken(StringRef Str, SMLoc S) {
    return std::make_unique<RH850Operand>(Token{Str.str()}, S, S);
  }

  static std::unique_ptr<RH850Operand> createReg(MCRegister Reg, SMLoc S,
                                                 SMLoc E) {
    return std::make_unique<RH850Operand>(Reg, S, E);
  }
};

class RH850AsmParser : public MCTargetAsmParser {
  SMLoc getLoc() const { return getParser().getTok().getLoc(); }

  bool parseOperand(OperandVector &Operands, StringRef Mnemonic);

  bool parseRegister(MCRegister &Reg, SMLoc &StartLoc, SMLoc &EndLoc) override {
    if (!tryParseRegister(Reg, StartLoc, EndLoc).isSuccess())
      return Error(StartLoc, "invalid register name");
    return false;
  }

  ParseStatus tryParseRegister(MCRegister &Reg, SMLoc &StartLoc,
                               SMLoc &EndLoc) override;

  bool parseInstruction(ParseInstructionInfo &, StringRef, SMLoc,
                        OperandVector &) override;

  bool matchAndEmitInstruction(SMLoc IDLoc, unsigned &Opcode,
                               OperandVector &Operands, MCStreamer &Out,
                               uint64_t &ErrorInfo,
                               bool MatchingInlineAsm) override;

  // Check instruction constraints.
  bool validateInstruction(MCInst &Inst, OperandVector &Operands);

  /// Helper for processing MC instructions that have been successfully matched
  /// by matchAndEmitInstruction. Modifications to the emitted instructions,
  /// like the expansion of pseudo instructions (e.g., "li"), can be performed
  /// in this method.
  bool processInstruction(MCInst &Inst, SMLoc IDLoc, OperandVector &Operands,
                          MCStreamer &Out);

// Auto-generated instruction matching functions
#define GET_ASSEMBLER_HEADER
#include "RH850GenAsmMatcher.inc"

public:
  RH850AsmParser(const MCSubtargetInfo &STI, MCAsmParser &Parser,
                 const MCInstrInfo &MII, const MCTargetOptions &Options)
      : MCTargetAsmParser(Options, STI, MII) {
    MCAsmParserExtension::Initialize(Parser);
  }
};
} // end anonymous namespace

#define GET_REGISTER_MATCHER
#define GET_SUBTARGET_FEATURE_NAME
#define GET_MATCHER_IMPLEMENTATION
#define GET_MNEMONIC_SPELL_CHECKER
#include "RH850GenAsmMatcher.inc"

bool RH850AsmParser::validateInstruction(MCInst &Inst,
                                         OperandVector &Operands) {
  unsigned Opcode = Inst.getOpcode();
  if (Opcode == RH850::And) {
    // TODO Based on how we can represenbt the constraint that
    // outside register is reg 2, add some validation.
    return false;
  }
  return true;
}

/// Looks at a token type and creates the relevant operand from this
/// information, adding to Operands. If operand was parsed, returns false, else
/// true.
bool RH850AsmParser::parseOperand(OperandVector &Operands, StringRef Mnemonic) {
  // Attempt to parse token as a register.
  auto &Lexer = getLexer();

  if (!Lexer.is(AsmToken::Identifier)) {
    Error(getLoc(), "unknown operand");
    return false;
  }

  SMLoc S = getLoc();
  auto Token = Lexer.getTok();
  auto Identifier = Token.getIdentifier();
  MCRegister Reg = MatchRegisterName(Identifier);
  if (!Reg) {
    Error(getLoc(), "Invalid register identifier");
    return true;
  }

  SMLoc E = Token.getEndLoc();
  Lexer.Lex();
  Operands.push_back(RH850Operand::createReg(Reg, S, E));

  return false;
}

ParseStatus RH850AsmParser::tryParseRegister(MCRegister &Reg, SMLoc &StartLoc,
                                             SMLoc &EndLoc) {
  const AsmToken &Tok = getParser().getTok();
  StartLoc = Tok.getLoc();
  EndLoc = Tok.getEndLoc();
  StringRef Name = getLexer().getTok().getIdentifier();

  Reg = MatchRegisterName(Name);
  if (!Reg)
    return ParseStatus::NoMatch;

  getParser().Lex(); // Eat identifier token.
  return ParseStatus::Success;
}

bool RH850AsmParser::parseInstruction(ParseInstructionInfo &Info,
                                      StringRef Name, SMLoc NameLoc,
                                      OperandVector &Operands) {
  // First operand is token for instruction
  Operands.push_back(RH850Operand::createToken(Name, NameLoc));

  MCAsmLexer &lexer = getLexer();
  // If there are no more operands, then finish
  if (lexer.is(AsmToken::EndOfStatement)) {
    getParser().Lex(); // Consume the EndOfStatement.
    return false;
  }

  // Parse until end of statement, consuming commas between operands
  do {
    // Parse next operand
    if (parseOperand(Operands, Name))
      return true;
  } while (parseOptionalToken(AsmToken::Comma));

  if (getParser().parseEOL("unexpected token")) {
    getParser().eatToEndOfStatement();
    return true;
  }

  return false;
}

bool RH850AsmParser::processInstruction(MCInst &Inst, SMLoc IDLoc, OperandVector &Operands,
                          MCStreamer &Out) {
  Inst.setLoc(IDLoc);
  Out.emitInstruction(Inst, getSTI());
  return false;
}

bool RH850AsmParser::matchAndEmitInstruction(SMLoc IDLoc, unsigned &Opcode,
                                             OperandVector &Operands,
                                             MCStreamer &Out,
                                             uint64_t &ErrorInfo,
                                             bool MatchingInlineAsm) {
  MCInst Inst;
  FeatureBitset MissingFeatures;

  auto Result = MatchInstructionImpl(Operands, Inst, ErrorInfo, MissingFeatures,
                                     MatchingInlineAsm);

  switch (Result) {
  default:
    break;
  case Match_Success:
    if (validateInstruction(Inst, Operands))
      return true;
    return processInstruction(Inst, IDLoc, Operands, Out);
  case Match_MissingFeature: {
    assert(MissingFeatures.any() && "Unknown missing features!");
    bool FirstFeature = true;
    std::string Msg = "instruction requires the following:";
    for (unsigned i = 0, e = MissingFeatures.size(); i != e; ++i) {
      if (MissingFeatures[i]) {
        Msg += FirstFeature ? " " : ", ";
        Msg += getSubtargetFeatureName(i);
        FirstFeature = false;
      }
    }
    return Error(IDLoc, Msg);
  }
  case Match_MnemonicFail: {
    FeatureBitset FBS = ComputeAvailableFeatures(getSTI().getFeatureBits());
    std::string Suggestion = RH850MnemonicSpellCheck(
        ((RH850Operand &)*Operands[0]).getToken(), FBS, 0);
    return Error(IDLoc, "unrecognized instruction mnemonic" + Suggestion);
  }
  case Match_InvalidOperand: {
    SMLoc ErrorLoc = IDLoc;
    if (ErrorInfo != ~0ULL) {
      if (ErrorInfo >= Operands.size())
        return Error(ErrorLoc, "too few operands for instruction");

      ErrorLoc = ((RH850Operand &)*Operands[ErrorInfo]).getStartLoc();
      if (ErrorLoc == SMLoc())
        ErrorLoc = IDLoc;
    }
    return Error(ErrorLoc, "invalid operand for instruction");
  }
  }
  llvm_unreachable("Unknown match type detected!");
}

extern "C" LLVM_EXTERNAL_VISIBILITY void LLVMInitializeRH850AsmParser() {
  RegisterMCAsmParser<RH850AsmParser> X(getTheRH850Target());
}
