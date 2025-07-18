add_llvm_component_group(RH850)

set(LLVM_TARGET_DEFINITIONS RH850.td)

tablegen(LLVM RH850GenRegisterInfo.inc -gen-register-info)
tablegen(LLVM RH850GenInstrInfo.inc -gen-instr-info)

add_public_tablegen_target(RH850CommonTableGen)

add_llvm_target(RH850CodeGen
  RH850InstrInfo.cpp
  RH850RegisterInfo.cpp
  RH850TargetMachine.cpp

  LINK_COMPONENTS
  CodeGen
  Core
  RH850Info
  Support
  Target

  ADD_TO_COMPONENT
  RH850
  )

add_subdirectory(TargetInfo)
