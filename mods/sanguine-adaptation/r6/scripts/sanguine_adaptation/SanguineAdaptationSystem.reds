module SanguineAdaptation

public enum SanguineKillMethod {
  Invalid = 0,
  Firearm = 1,
  Melee = 2,
  Quickhack = 3
}

public class SanguineAdaptationSystem extends ScriptableSystem {
  private persistent let m_schemaVersion: Int32;
  private persistent let m_totalKills: Int32;
  private persistent let m_firearmKills: Int32;
  private persistent let m_meleeKills: Int32;
  private persistent let m_quickhackKills: Int32;

  private let m_enabled: Bool;
  private let m_notifications: Bool;
  private let m_killsPerMilestone: Int32;
  private let m_healthPerMilestone: Int32;
  private let m_maximumBonus: Int32;
  private let m_processedVictims: array<EntityID>;
  private let m_player: wref<PlayerPuppet>;
  private let m_healthModifier: ref<gameStatModifierData>;
  private let m_lastDecision: CName;

  public static func GetInstance(game: GameInstance) -> ref<SanguineAdaptationSystem> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(
      n"SanguineAdaptation.SanguineAdaptationSystem"
    ) as SanguineAdaptationSystem;
  }

  protected func OnAttach() {
    if Equals(this.m_schemaVersion, 0) {
      this.m_schemaVersion = 1;
    };

    this.m_enabled = true;
    this.m_notifications = true;
    this.m_killsPerMilestone = 25;
    this.m_healthPerMilestone = 1;
    this.m_maximumBonus = 20;
    this.m_lastDecision = n"ready";
    ArrayClear(this.m_processedVictims);
  }

  protected func OnDetach() {
    this.RemoveHealthModifier();
    this.m_player = null;
    ArrayClear(this.m_processedVictims);
  }

  public func Configure(
    enabled: Bool,
    notifications: Bool,
    killsPerMilestone: Int32,
    healthPerMilestone: Int32,
    maximumBonus: Int32
  ) {
    this.m_enabled = enabled;
    this.m_notifications = notifications;
    this.m_killsPerMilestone = Clamp(killsPerMilestone, 5, 200);
    this.m_healthPerMilestone = Clamp(healthPerMilestone, 1, 10);
    this.m_maximumBonus = Clamp(maximumBonus, 0, 100);
    this.RefreshHealthModifier();
  }

  public func AttachPlayer(player: ref<PlayerPuppet>) {
    if !IsDefined(player) || player.IsReplacer() {
      return;
    };

    this.RemoveHealthModifier();
    this.m_player = player;
    this.RefreshHealthModifier();
  }

  public func RecordKill(method: SanguineKillMethod, victimID: EntityID) -> Bool {
    let previousBonus: Int32;
    let currentBonus: Int32;

    if !this.m_enabled {
      this.m_lastDecision = n"disabled";
      return false;
    };

    if !this.IsSchemaCompatible() {
      this.m_lastDecision = n"schema_mismatch";
      return false;
    };

    if Equals(method, SanguineKillMethod.Invalid) {
      this.m_lastDecision = n"ambiguous_attack";
      return false;
    };

    if ArrayContains(this.m_processedVictims, victimID) {
      this.m_lastDecision = n"duplicate_victim";
      return false;
    };

    previousBonus = this.GetHealthBonus();
    ArrayPush(this.m_processedVictims, victimID);
    if ArraySize(this.m_processedVictims) > 512 {
      ArrayErase(this.m_processedVictims, 0);
    };

    this.m_totalKills += 1;
    switch method {
      case SanguineKillMethod.Firearm:
        this.m_firearmKills += 1;
        break;
      case SanguineKillMethod.Melee:
        this.m_meleeKills += 1;
        break;
      case SanguineKillMethod.Quickhack:
        this.m_quickhackKills += 1;
        break;
      default:
        return false;
    };

    this.m_lastDecision = n"counted";
    currentBonus = this.GetHealthBonus();
    if NotEquals(previousBonus, currentBonus) {
      this.RefreshHealthModifier();
      if this.m_notifications {
        this.ShowMilestoneNotification(currentBonus);
      };
    };
    return true;
  }

  public func ResetProgress() {
    this.m_totalKills = 0;
    this.m_firearmKills = 0;
    this.m_meleeKills = 0;
    this.m_quickhackKills = 0;
    this.m_lastDecision = n"reset";
    ArrayClear(this.m_processedVictims);
    this.RefreshHealthModifier();
  }

  public func IsSchemaCompatible() -> Bool {
    return Equals(this.m_schemaVersion, 1);
  }

  public func GetSchemaVersion() -> Int32 {
    return this.m_schemaVersion;
  }

  public func GetTotalKills() -> Int32 {
    return this.m_totalKills;
  }

  public func GetFirearmKills() -> Int32 {
    return this.m_firearmKills;
  }

  public func GetMeleeKills() -> Int32 {
    return this.m_meleeKills;
  }

  public func GetQuickhackKills() -> Int32 {
    return this.m_quickhackKills;
  }

  public func GetLastDecision() -> CName {
    return this.m_lastDecision;
  }

  public func GetHealthBonus() -> Int32 {
    let milestones: Int32;
    let computedBonus: Int32;

    if !this.m_enabled || !this.IsSchemaCompatible() {
      return 0;
    };

    milestones = this.m_totalKills / this.m_killsPerMilestone;
    computedBonus = milestones * this.m_healthPerMilestone;
    return Min(computedBonus, this.m_maximumBonus);
  }

  public func GetKillsUntilNextMilestone() -> Int32 {
    let remainder: Int32;

    if !this.m_enabled || !this.IsSchemaCompatible() || this.GetHealthBonus() >= this.m_maximumBonus {
      return 0;
    };

    remainder = this.m_totalKills % this.m_killsPerMilestone;
    if Equals(remainder, 0) {
      return this.m_killsPerMilestone;
    };
    return this.m_killsPerMilestone - remainder;
  }

  private func RefreshHealthModifier() {
    let bonus: Int32;

    this.RemoveHealthModifier();
    if !IsDefined(this.m_player) {
      return;
    };

    bonus = this.GetHealthBonus();
    if bonus <= 0 {
      return;
    };

    this.m_healthModifier = SanguineHealthModifier.Create(bonus);
    SanguineHealthModifier.Add(this.m_player, this.m_healthModifier);
  }

  private func RemoveHealthModifier() {
    if IsDefined(this.m_player) && IsDefined(this.m_healthModifier) {
      SanguineHealthModifier.Remove(this.m_player, this.m_healthModifier);
    };
    this.m_healthModifier = null;
  }

  private func ShowMilestoneNotification(bonus: Int32) {
    let message: SimpleScreenMessage;

    if !IsDefined(this.m_player) {
      return;
    };

    message.isShown = true;
    message.duration = 3.00;
    message.message = "Sanguine Adaptation: +" + ToString(bonus) + " Health";
    GameInstance.GetBlackboardSystem(this.m_player.GetGame())
      .Get(GetAllBlackboardDefs().UI_Notifications)
      .SetVariant(GetAllBlackboardDefs().UI_Notifications.OnscreenMessage, ToVariant(message), true);
  }
}

@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  let system: ref<SanguineAdaptationSystem>;

  if !this.IsReplacer() {
    system = SanguineAdaptationSystem.GetInstance(this.GetGame());
    if IsDefined(system) {
      system.AttachPlayer(this);
    };
  };

  return result;
}

