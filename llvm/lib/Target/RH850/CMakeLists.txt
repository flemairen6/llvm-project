add_llvm_component_group(RH850)

add_llvm_target(RH850CodeGen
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
