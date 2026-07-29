module SanguineContractWrappedSignature

@wrapMethod(NPCPuppet)
protected cb func OnDeath() -> Bool {
  return wrappedMethod();
}
