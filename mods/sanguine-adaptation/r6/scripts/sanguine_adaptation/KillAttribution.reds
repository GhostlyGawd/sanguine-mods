module SanguineAdaptation

public abstract class SanguineKillAttribution {
  public static func Process(victim: ref<NPCPuppet>, evt: ref<gameDeathEvent>) {
    let system: ref<SanguineAdaptationSystem>;
    let method: SanguineKillMethod;

    if !IsDefined(victim) || !IsDefined(evt) || !IsDefined(evt.instigator) {
      return;
    };

    if !evt.instigator.IsPlayer() {
      return;
    };

    if victim.IsCharacterPolice() || victim.IsPlayerCompanion() {
      return;
    };

    if victim.IsCharacterCivilian() {
      return;
    };

    method = victim.SanguineAdaptationClassifyKill();
    if Equals(method, SanguineKillMethod.Invalid) {
      return;
    };

    system = SanguineAdaptationSystem.GetInstance(victim.GetGame());
    if IsDefined(system) {
      system.RecordKill(method, victim.GetEntityID());
    };
  }

}

@addMethod(NPCPuppet)
public func SanguineAdaptationClassifyKill() -> SanguineKillMethod {
  if Equals(this.GetLastHitAttackType(), gamedataAttackType.Hack)
    || this.HasLastHitFlag(hitFlag.QuickHack) {
    return SanguineKillMethod.Quickhack;
  };

  if Equals(this.GetLastHitAttackType(), gamedataAttackType.Melee) {
    return SanguineKillMethod.Melee;
  };

  if Equals(this.GetLastHitAttackType(), gamedataAttackType.Ranged) {
    return SanguineKillMethod.Firearm;
  };

  return SanguineKillMethod.Invalid;
}

@wrapMethod(NPCPuppet)
protected cb func OnDeath(evt: ref<gameDeathEvent>) -> Bool {
  let result: Bool = wrappedMethod(evt);
  SanguineKillAttribution.Process(this, evt);
  return result;
}
