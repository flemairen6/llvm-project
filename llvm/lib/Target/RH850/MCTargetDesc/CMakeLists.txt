add_llvm_component_library(LLVMRH850Desc
  RH850MCTargetDesc.cpp

  LINK_COMPONENTS
  CodeGenTypes
  MC
  RH850Info
  Support
  TargetParser

  ADD_TO_COMPONENT
  RH850
  )
