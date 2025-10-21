//===-- RH850AsmParser.cpp - Parse RH850 assembly to MCInst instructions --===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/RH850InstPrinter.h"
#include "MCTargetDesc/RH850MCExpr.h"
#include "MCTargetDesc/RH850MCTargetDesc.h"
#include "TargetInfo/RH850TargetInfo.h"

#include "llvm/ADT/STLExtras.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/ADT/StringRef.h"
#include "llvm/IR/DebugInfoMetadata.h"
#include "llvm/IR/Value.h"
#include "llvm/MC/MCAsmMacro.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCParser/AsmLexer.h"
#include "llvm/MC/MCParser/MCAsmParser.h"
#include "llvm/MC/MCParser/MCAsmParserExtension.h"
#include "llvm/MC/MCParser/MCParsedAsmOperand.h"
#include "llvm/MC/MCParser/MCTargetAsmParser.h"
#include "llvm/MC/MCRegister.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/MC/MCStreamer.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/Support/ErrorHandling.h"
#include "llvm/Support/FormatVariadic.h"
#include "llvm/Support/SMLoc.h"

#include <cassert>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <utility>
#include <variant>

using namespace llvm;

using llvm::RH850::PosWidthOp;
using llvm::RH850::RegList;

#define DEBUG_TYPE "rh850-asm-parser"

namespace {
enum struct SignSema : uint8_t { Unsigned = 0, Signed = 1 };
enum struct RegSign : uint8_t { None = 0, Minus = 1, Plus = 2 };

struct ImmTypeBase {
  uint8_t const BitWidth;
  SignSema const Signedness;

protected:
  constexpr ImmTypeBase(uint8_t BW, SignSema S) : BitWidth{BW}, Signedness{S} {
    assert(BW <= 32);
  }
};

using ImmValidationResult = std::optional<std::string>;

template <typename... Checkers> struct CheckerList {};

template <typename... Checkers> struct LiteralTypeBase : public ImmTypeBase {
protected:
  using ImmTypeBase::ImmTypeBase;
  using checkers_t = CheckerList<Checkers...>;

public:
  bool IsValidValue(int64_t ToCheck) const {
    return !(DiagnosticFor(ToCheck).has_value());
  }
  ImmValidationResult DiagnosticFor(int64_t ToCheck) const {
    for (ImmValidationResult Diag :
         {Checkers{}.GetDiagnosticFor(ToCheck, *this)...}) {
      if (Diag.has_value())
        return Diag;
    }
    return std::nullopt;
  }
};

struct NoNegOnUnsignChecker {
  ImmValidationResult GetDiagnosticFor(int64_t ToCheck,
                                       ImmTypeBase const &Type) {
    if (Type.Signedness == SignSema::Unsigned && ToCheck < 0)
      return "expecting positive value";
    return std::nullopt;
  }
};

struct FitOnWidthChecker {
  ImmValidationResult GetDiagnosticFor(int64_t ToCheck,
                                       ImmTypeBase const &Type) {
    int64_t Limit = int64_t{1}
                    << (Type.BitWidth - (Type.Signedness == SignSema::Signed));
    if (ToCheck >= Limit ||
        (Type.Signedness == SignSema::Signed && ToCheck < -Limit))
      return llvm::formatv("value should fit on {} bits", Type.BitWidth);
    return std::nullopt;
  }
};

struct EvenChecker {
  ImmValidationResult GetDiagnosticFor(int64_t ToCheck, ImmTypeBase const &) {
    if (ToCheck & 1)
      return "expecting even value";
    return std::nullopt;
  }
};
struct NonZeroChecker {
  ImmValidationResult GetDiagnosticFor(int64_t ToCheck, ImmTypeBase const &) {
    if (ToCheck == 0)
      return "expecting non null value";
    return std::nullopt;
  }
};

struct ImmediateType
    : public LiteralTypeBase<NoNegOnUnsignChecker, FitOnWidthChecker> {
private:
  constexpr ImmediateType(uint8_t BW, SignSema S) : LiteralTypeBase{BW, S} {};

public:
  template <uint8_t BW, SignSema S>
  static constexpr ImmediateType ConstexprFactory() {
    static_assert(BW <= 32);
    return ImmediateType{BW, S};
  }
};

struct DispType : LiteralTypeBase<FitOnWidthChecker, EvenChecker> {
private:
  constexpr DispType(uint8_t BW) : LiteralTypeBase{BW, SignSema::Signed} {};

public:
  template <uint8_t BW> static constexpr DispType ConstexprFactory() {
    static_assert(BW <= 32);
    return DispType{BW};
  }
};

struct CallSymbol{
  MCExpr const *Val;
};

struct ExceptionVecType : LiteralTypeBase<FitOnWidthChecker, NonZeroChecker> {
  constexpr ExceptionVecType() : LiteralTypeBase{4, SignSema::Unsigned} {}
};

bool operator==(ImmTypeBase const &lhs, ImmTypeBase const &rhs) {
  return rhs.BitWidth == lhs.BitWidth && rhs.Signedness == lhs.Signedness;
}

constexpr ExceptionVecType NonZeroVec4Type{};

class RH850Operand : public MCParsedAsmOperand {
private:
  struct Token {
    std::string Value;
  };

  struct Mem {};

  struct RegisterInfo {
    MCRegister Reg;
    bool IsBracketed{false};
    RegSign Sign{RegSign::None};
  };

  template <typename TypeT> struct TypedNumeric {
    using ValT = int64_t;
    const ValT Value;
    const TypeT Type;

    TypedNumeric(ValT Val, TypeT T) : Value{Val}, Type{T} {
      assert(T.IsValidValue(Val));
    }
  };

  using Disp = TypedNumeric<DispType>;
  using Immediate = TypedNumeric<ImmediateType>;
  using ExceptionVec = TypedNumeric<ExceptionVecType>;

  using content_t = std::variant<RegisterInfo, Token, Mem, Immediate, Disp,
                                 RegList, PosWidthOp, ExceptionVec, CallSymbol>;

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
  inline void addDispOperand(MCInst &Inst, unsigned N) const {
    assert(N == 1 && "Invalid number of operands!");
    Inst.addOperand(MCOperand::createImm(getDisp()));
  }

  inline void addImmOperand(MCInst &Inst, unsigned N) const {
    assert(N == 1 && "Invalid number of operands!");
    Inst.addOperand(MCOperand::createImm(getImm()));
  }

  inline void addImmOperands(MCInst &Inst, unsigned N) const {
    addImmOperand(Inst, N);
  }

  inline void addNZVecOperand(MCInst &Inst, unsigned N) const {
    assert(N == 1 && "Invalid number of operands!");
    Inst.addOperand(MCOperand::createImm(getNZVec()));
  }

  MCRegister getReg() const override {
    return get<RegisterInfo>(OpPayload).Reg;
  }

  int64_t getRegList() const { return get<RegList>(OpPayload).getFlag(); }

  int64_t getPosWidth() const { return get<PosWidthOp>(OpPayload).getFlag(); }

  int64_t getDisp() const { return get<Disp>(OpPayload).Value; }

  int64_t getImm() const { return get<Immediate>(OpPayload).Value; }

  int64_t getNZVec() const { return get<ExceptionVec>(OpPayload).Value; }

  std::string_view getToken() const { return get<Token>(OpPayload).Value; }

  RH850Operand(content_t Payload, SMLoc StartLoc, SMLoc EndLoc)
      : MCParsedAsmOperand{}, OpPayload{Payload}, StartLoc{StartLoc},
        EndLoc{EndLoc} {}

  bool isToken() const override { return isStoredType<Token>(); }

  bool isReg() const override { return isStoredType<RegisterInfo>(); }

  bool isBracketedReg() const {
    return isStoredType<RegisterInfo>() &&
           get<RegisterInfo>(OpPayload).IsBracketed;
  }

  bool isBracketedRegPos() const {
    return isBracketedReg() &&
           get<RegisterInfo>(OpPayload).Sign == RegSign::Plus;
  }

  bool isCallSymbol() const { return isStoredType<CallSymbol>(); }

  bool isBracketedRegNeg() const {
    return isBracketedReg() &&
           get<RegisterInfo>(OpPayload).Sign == RegSign::Minus;
  }

  bool isRegList() const { return isStoredType<RegList>(); }

  bool isMem() const override { return isStoredType<Mem>(); }

  bool isImm() const override { return isStoredType<Immediate>(); }

  bool isDisp() const { return isStoredType<Disp>(); }

  bool isPosWidth() const { return isStoredType<PosWidthOp>(); }

  inline bool isImmOfKind(ImmediateType Type) const {
    return isImm() && get<Immediate>(OpPayload).Type == Type;
  }

  inline bool isDispOfKind(DispType Type) const {
    return isDisp() && get<Disp>(OpPayload).Type == Type;
  }

  template <size_t width, SignSema sema> bool isImm() const {
    constexpr ImmediateType TargetType =
        ImmediateType::ConstexprFactory<width, sema>();
    return isImmOfKind(TargetType);
  }

  template <size_t width> bool isDisp() const {
    constexpr DispType TargetType = DispType::ConstexprFactory<width>();
    return isDispOfKind(TargetType);
  }

  bool isNonZeroVec4AsmOp() const { return isStoredType<ExceptionVec>(); }

  SMLoc getEndLoc() const override { return EndLoc; }

  SMLoc getStartLoc() const override { return StartLoc; }

  void print(raw_ostream &OS, const MCAsmInfo &) const override {
    std::visit([&OS](auto const &Payload) { printPayload(Payload, OS); },
               OpPayload);
  }

  // Used by the TableGen Code
  void addRegOperands(MCInst &Inst, unsigned N) const {
    assert(N == 1 && "Invalid number of operands!");
    Inst.addOperand(MCOperand::createReg(getReg()));
  }

  void addBracketedRegOperands(MCInst &Inst, unsigned N) const {
    addRegOperands(Inst, N);
  }

  void addBracketedRegPosOperands(MCInst &Inst, unsigned N) const {
    addRegOperands(Inst, N);
  }

  void addBracketedRegNegOperands(MCInst &Inst, unsigned N) const {
    addRegOperands(Inst, N);
  }

  void addRegListOperands(MCInst &Inst, unsigned N) const {
    assert(N == 1 && "Invalid number of operands!");
    Inst.addOperand(MCOperand::createImm(getRegList()));
  }

  void addPosWidthOperands(MCInst &Inst, unsigned N) const {
    assert(N == 1 && "Invalid number of operands!");
    Inst.addOperand(MCOperand::createImm(getPosWidth()));
  }

  static std::unique_ptr<RH850Operand> createImm(int64_t V, ImmediateType Type,
                                                 SMLoc S, SMLoc E) {
    return std::make_unique<RH850Operand>(Immediate{V, Type}, S, E);
  }

  static std::unique_ptr<RH850Operand>
  createNonZeroVec(int64_t V, ExceptionVecType Type, SMLoc S, SMLoc E) {
    return std::make_unique<RH850Operand>(ExceptionVec{V, Type}, S, E);
  }

  static std::unique_ptr<RH850Operand> createDisp(int64_t V, DispType Type,
                                                  SMLoc S, SMLoc E) {
    return std::make_unique<RH850Operand>(Disp{static_cast<int32_t>(V), Type},
                                          S, E);
  }

  static std::unique_ptr<RH850Operand> createToken(StringRef Str, SMLoc S) {
    return std::make_unique<RH850Operand>(Token{Str.str()}, S, S);
  }

  static std::unique_ptr<RH850Operand> createRegList(RegList regList, SMLoc S,
                                                     SMLoc E) {
    return std::make_unique<RH850Operand>(regList, S, E);
  }

  static std::unique_ptr<RH850Operand> createReg(MCRegister Reg, SMLoc S,
                                                 SMLoc E) {
    return std::make_unique<RH850Operand>(RegisterInfo{Reg, false}, S, E);
  }

  static std::unique_ptr<RH850Operand>
  createBracketedReg(MCRegister Reg, RegSign Rs, SMLoc S, SMLoc E) {
    return std::make_unique<RH850Operand>(RegisterInfo{Reg, true, Rs}, S, E);
  }

  static std::unique_ptr<RH850Operand> createPosOp(int64_t Pos, int64_t Width,
                                                   SMLoc S, SMLoc E) {
    return std::make_unique<RH850Operand>(PosWidthOp{Pos, Width}, S, E);
  }

  static std::unique_ptr<RH850Operand> createGlobalAddr(const MCExpr *Val, SMLoc S,
                                                 SMLoc E) {
    return std::make_unique<RH850Operand>(CallSymbol{Val}, S, E);
  }
};

class RH850AsmParser : public MCTargetAsmParser {
private:
  template <typename VerificationType,
            std::unique_ptr<RH850Operand> OperandBuilder(
                int64_t, VerificationType, SMLoc, SMLoc)>
  ParseStatus parseInt(VerificationType T, OperandVector &Operands) {
    AsmLexer &Lexer = getLexer();
    auto StartTok = Lexer.getTok();
    bool isNegValue = StartTok.is(AsmToken::TokenKind::Minus);
    if (isNegValue) {
      if (T.Signedness != SignSema::Signed) {
        Error(StartTok.getLoc(), "expecting an unsigned value");
        return ParseStatus::Failure;
      }
      Lexer.Lex();
    }
    auto IntTok = Lexer.getTok();
    if (IntTok.isNot(AsmToken::TokenKind::Integer)) {
      if (isNegValue) {
        Lexer.UnLex(StartTok);
        Error(IntTok.getLoc(), "expecting integer value");
        return ParseStatus::Failure;
      }
      return ParseStatus::NoMatch;
    }
    int64_t ParsedValue = IntTok.getIntVal();
    if (isNegValue)
      ParsedValue *= -1;
    ImmValidationResult Diag = T.DiagnosticFor(ParsedValue);
    if (Diag.has_value()) {
      if (isNegValue)
        Lexer.UnLex(StartTok);
      Error(StartTok.getLoc(), *Diag);
      return ParseStatus::Failure;
    }
    Lexer.Lex();
    Operands.push_back(
        OperandBuilder(ParsedValue, T, StartTok.getLoc(), IntTok.getEndLoc()));
    return ParseStatus::Success;
  }

  SMLoc getLoc() const { return getParser().getTok().getLoc(); }

  bool parseOperand(OperandVector &Operands, StringRef Mnemonic);

  bool parseRegister(MCRegister &Reg, SMLoc &StartLoc, SMLoc &EndLoc) override {
    if (!tryParseRegister(Reg, StartLoc, EndLoc).isSuccess())
      return Error(StartLoc, "invalid register name");
    return false;
  }

  ParseStatus parseCallSymbol(OperandVector &Operands);

  ParseStatus tryParseRegister(MCRegister &Reg, SMLoc &StartLoc,
                               SMLoc &EndLoc) override;

  template <uint8_t, SignSema>
  inline ParseStatus tryParseImmXBits32(OperandVector &Operands);

  inline ParseStatus tryParseRegList(OperandVector &Operands);

  inline ParseStatus tryParsePosWidth(OperandVector &Operands);

  inline ParseStatus tryParseNonZeroVec(OperandVector &Operands);

  template <RegSign rs = RegSign::None,
            AsmToken::TokenKind tk = AsmToken::TokenKind::Eof>
  ParseStatus tryParseBracketedReg(OperandVector &Operands);

  template <uint8_t> inline ParseStatus tryParseDisp(OperandVector &Operands);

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

  enum RH850MatchResultTy : unsigned {
    Match_Dummy = FIRST_TARGET_MATCH_RESULT_TY,
#define GET_OPERAND_DIAGNOSTIC_TYPES
#include "RH850GenAsmMatcher.inc"
#undef GET_OPERAND_DIAGNOSTIC_TYPES
  };
};
} // end anonymous namespace

#define GET_REGISTER_MATCHER
#define GET_SUBTARGET_FEATURE_NAME
#define GET_MATCHER_IMPLEMENTATION
#define GET_MNEMONIC_SPELL_CHECKER
#include "RH850GenAsmMatcher.inc"

bool RH850AsmParser::validateInstruction(MCInst &Inst,
                                         OperandVector &Operands) {
  return false;
}

ParseStatus RH850AsmParser::parseCallSymbol(OperandVector &Operands) {
  SMLoc S = getLoc();
  const MCExpr *Res;

  if (getLexer().getKind() != AsmToken::Identifier)
    return ParseStatus::NoMatch;
  std::string Identifier(getTok().getIdentifier());

  if (!getLexer().peekTok().is(AsmToken::EndOfStatement)) {
    // Avoid parsing the register in `call rd, foo` as a call symbol.
    return ParseStatus::NoMatch;
  } else {
    Lex();
  }

  SMLoc E = SMLoc::getFromPointer(S.getPointer() + Identifier.size());

  MCSymbol *Sym = getContext().getOrCreateSymbol(Identifier);
  Res = MCSymbolRefExpr::create(Sym, getContext());
  Res = RH850MCExpr::create(Res, RH850MCExpr::Specifier::VK_CALL, getContext());
  Operands.push_back(RH850Operand::createGlobalAddr(Res, S, E));
  return ParseStatus::Success;
}

/// Looks at a token type and creates the relevant operand from this
/// information, adding to Operands. If operand was parsed, returns false, else
/// true.
bool RH850AsmParser::parseOperand(OperandVector &Operands, StringRef Mnemonic) {
  // Check if the current operand has a custom associated parser, if so, try to
  // custom parse the operand, or fallback to the general approach.
  ParseStatus Result =
      MatchOperandParserImpl(Operands, Mnemonic, /*ParseForAllFeatures=*/true);
  if (Result.isSuccess())
    return false;
  if (Result.isFailure())
    return true;

  auto &Lexer = getLexer();

  SMLoc S = getLoc();
  auto Token = Lexer.getTok();
  SMLoc E = Token.getEndLoc();

  switch (Lexer.getKind()) {
  default:
    Error(S, "unknown operand");
    return true;
  case AsmToken::TokenKind::Identifier: {
    auto Identifier = Token.getIdentifier();
    MCRegister Reg = MatchRegisterName(Identifier);
    if (!Reg) {
      Error(S, "Invalid register identifier");
      return true;
    }
    Operands.push_back(RH850Operand::createReg(Reg, S, E));
    break;
  }
  }
  Lexer.Lex();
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

template <uint8_t BW, SignSema S>
ParseStatus RH850AsmParser::tryParseImmXBits32(OperandVector &Operands) {
  ImmediateType Type = ImmediateType::ConstexprFactory<BW, S>();
  return parseInt<ImmediateType, RH850Operand::createImm>(Type, Operands);
}

ParseStatus RH850AsmParser::tryParseNonZeroVec(OperandVector &Operands) {
  return parseInt<ExceptionVecType, RH850Operand::createNonZeroVec>(
      NonZeroVec4Type, Operands);
}

ParseStatus RH850AsmParser::tryParsePosWidth(OperandVector &Operands) {
  AsmLexer &Lexer = getLexer();
  if (Lexer.isNot(AsmToken::TokenKind::Integer))
    return ParseStatus::NoMatch;
  llvm::SmallVector<AsmToken> Lexed{};
  auto errorAndClean = [&Lexed, &Lexer, this](llvm::StringRef error) {
    auto Loc = Lexer.getLoc();
    for (auto &Token : llvm::reverse(Lexed))
      Lexer.UnLex(Token);
    Error(Loc, error);
  };
  Lexed.push_back(Lexer.getTok());
  Lexer.Lex();
  if (Lexer.isNot(AsmToken::TokenKind::Comma)) {
    errorAndClean("expecting a comma");
    return ParseStatus::Failure;
  }
  Lexed.push_back(Lexer.getTok());
  Lexer.Lex();
  if (Lexer.isNot(AsmToken::TokenKind::Integer)) {
    errorAndClean("expecting an integer");
    return ParseStatus::Failure;
  }
  Lexed.push_back(Lexer.getTok());
  auto Pos = Lexed[0].getIntVal();
  auto Width = Lexed.back().getIntVal();
  Lexer.Lex();
  if (!PosWidthOp::isValid(Pos, Width)) {
    errorAndClean("invalid position or width");
    return ParseStatus::Failure;
  }
  Operands.push_back(RH850Operand::createPosOp(Pos, Width, Lexed[0].getLoc(),
                                               Lexed.back().getEndLoc()));
  return ParseStatus::Success;
}

ParseStatus RH850AsmParser::tryParseRegList(OperandVector &Operands) {
  AsmLexer &Lexer = getLexer();
  auto startLoc = Lexer.getLoc();
  SMLoc endLoc = Lexer.getTok().getEndLoc();
  RegList Res{};
  if (Lexer.is(AsmToken::TokenKind::Integer)) {
    int64_t ParsedValue = Lexer.getTok().getIntVal();
    if (!RegList::isValidValue(ParsedValue)) {
      Error(getLoc(), "invalid reglist encoding");
      return ParseStatus::Failure;
    }
    Lexer.Lex();
    // Valid cast, as checked above
    Res = RegList{static_cast<uint32_t>(ParsedValue)};
  } else {
    if (Lexer.isNot(AsmToken::TokenKind::Identifier))
      return ParseStatus::NoMatch;
    llvm::SmallVector<AsmToken> Lexed{};
    auto errorAndClean = [&Lexed, &Lexer, this](llvm::StringRef error) {
      auto Loc = Lexer.getLoc();
      for (auto &Token : llvm::reverse(Lexed))
        Lexer.UnLex(Token);
      Error(Loc, error);
    };
    auto continueParsing{true};
    while (continueParsing) {
      continueParsing = false;
      if (Lexer.isNot(AsmToken::TokenKind::Identifier)) {
        errorAndClean("expecting register identifier");
        return ParseStatus::Failure;
      }
      StringRef Name = getLexer().getTok().getIdentifier();
      MCRegister Reg = MatchRegisterName(Name);
      if (!RegList::isValidRegID(Reg)) {
        errorAndClean("expecting valid disposable register id");
        return ParseStatus::Failure;
      }
      Res.setRegister(Reg);
      Lexed.push_back(Lexer.getTok());
      Lexer.Lex();
      if (Lexer.is(AsmToken::Comma)) {
        AsmToken CommaTok = Lexer.getTok();
        Lexer.Lex();
        if (Lexer.is(AsmToken::Identifier)) {
          Lexed.push_back(CommaTok);
          continueParsing = true;
        } else {
          /// We have an other operand after the list
          /// which is not part of the list
          Lexer.UnLex(CommaTok);
        }
      }
    }
    endLoc = Lexed.back().getEndLoc();
  }
  Operands.push_back(RH850Operand::createRegList(Res, startLoc, endLoc));
  return ParseStatus::Success;
}

template <RegSign rs, AsmToken::TokenKind tk>
ParseStatus RH850AsmParser::tryParseBracketedReg(OperandVector &Operands) {
  llvm::SmallVector<AsmToken> Lexed{};
  AsmLexer &Lexer = getLexer();
  auto StartLoc = Lexer.getLoc();
  auto clean = [&Lexed, &Lexer]() {
    for (auto &Token : llvm::reverse(Lexed))
      Lexer.UnLex(Token);
  };
  auto errorAndClean = [&Lexer, &clean, this](llvm::StringRef error) {
    auto Loc = Lexer.getLoc();
    clean();
    Error(Loc, error);
  };
  if (Lexer.isNot(AsmToken::TokenKind::LBrac))
    return ParseStatus::NoMatch;
  Lexed.push_back(Lexer.getTok());
  Lexer.Lex();
  if (Lexer.isNot(AsmToken::TokenKind::Identifier)) {
    errorAndClean("expecting register identifier");
    return ParseStatus::Failure;
  }
  Lexed.push_back(Lexer.getTok());
  StringRef Name = Lexed.back().getIdentifier();
  MCRegister Reg = MatchRegisterName(Name);
  Lexer.Lex();
  if (!Reg) {
    errorAndClean("expecting valid register id");
    return ParseStatus::Failure;
  }
  if (Lexer.isNot(AsmToken::TokenKind::RBrac)) {
    errorAndClean("expecting closing bracket");
    return ParseStatus::Failure;
  }
  if constexpr (rs != RegSign::None) {
    Lexed.push_back(Lexer.getTok());
    Lexer.Lex();
    if (Lexer.isNot(tk)) {
      clean();
      return ParseStatus::NoMatch;
    }
  }
  SMLoc EndLoc = Lexer.getTok().getEndLoc();
  Lexer.Lex();
  Operands.push_back(
      RH850Operand::createBracketedReg(Reg, rs, StartLoc, EndLoc));
  return ParseStatus::Success;
}

template <uint8_t BW>
ParseStatus RH850AsmParser::tryParseDisp(OperandVector &Operands) {
  DispType Type = DispType::ConstexprFactory<BW>();
  return parseInt<DispType, RH850Operand::createDisp>(Type, Operands);
}

bool RH850AsmParser::parseInstruction(ParseInstructionInfo &Info,
                                      StringRef Name, SMLoc NameLoc,
                                      OperandVector &Operands) {
  applyMnemonicAliases(Name, getAvailableFeatures(), 0);
  // First operand is token for instruction
  Operands.push_back(RH850Operand::createToken(Name, NameLoc));

  AsmLexer &Lexer = getLexer();
  // If there are no more operands, then finish
  if (Lexer.is(AsmToken::EndOfStatement)) {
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

bool RH850AsmParser::processInstruction(MCInst &Inst, SMLoc IDLoc,
                                        OperandVector &Operands,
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
