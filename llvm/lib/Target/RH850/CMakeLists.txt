add_llvm_component_group(RH850)

set(LLVM_TARGET_DEFINITIONS RH850.td)

tablegen(LLVM RH850GenInstrInfo.inc -gen-instr-info)
tablegen(LLVM RH850GenRegisterInfo.inc -gen-register-info)
tablegen(LLVM RH850GenSubtargetInfo.inc -gen-subtarget)
tablegen(LLVM RH850GenMCCodeEmitter.inc -gen-emitter)
tablegen(LLVM RH850GenAsmWriter.inc -gen-asm-writer)
tablegen(LLVM RH850GenAsmMatcher.inc -gen-asm-matcher)
tablegen(LLVM RH850GenCallingConv.inc -gen-callingconv)

add_public_tablegen_target(RH850CommonTableGen)

add_llvm_target(RH850CodeGen
  GIsel/RH850CallLowering.cpp
  RH850AsmPrinter.cpp
  RH850InstrInfo.cpp
  RH850RegisterInfo.cpp
  RH850TargetMachine.cpp
  RH850Subtarget.cpp

  LINK_COMPONENTS
  AsmPrinter
  CodeGen
  Core
  GlobalISel
  MC
  RH850Desc
  RH850Info
  Support
  Target

  ADD_TO_COMPONENT
  RH850
  )

add_subdirectory(AsmParser)
add_subdirectory(MCTargetDesc)
add_subdirectory(TargetInfo)
