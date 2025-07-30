add_llvm_component_library(LLVMRH850AsmParser
  RH850AsmParser.cpp

  LINK_COMPONENTS
  MC
  MCParser
  RH850Desc
  RH850Info
  Support
  TargetParser

  ADD_TO_COMPONENT
  RH850
  )
