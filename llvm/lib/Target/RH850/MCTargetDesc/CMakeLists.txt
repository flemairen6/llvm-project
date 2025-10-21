add_llvm_component_library(LLVMRH850Desc
  RH850AsmBackend.cpp
  RH850ELFObjectWriter.cpp
  RH850InstPrinter.cpp
  RH850MCCodeEmitter.cpp
  RH850MCExpr.cpp
  RH850MCTargetDesc.cpp

  LINK_COMPONENTS
  CodeGenTypes
  MC
  RH850Info
  Support
  TargetParser

  DEPENDS
  RH850CommonTableGen

  ADD_TO_COMPONENT
  RH850
  )
