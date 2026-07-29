// Advisory declarations only. These are handwritten signatures, not game code.
// See ../provenance.json for source and limitation records.

public native struct EntityID {}
public native struct StatsObjectID {}
public native struct TweakDBID {}
public native struct Variant {}

public native class gameStatModifierData {}
public native class gameConstantStatModifierData extends gameStatModifierData {}

public enum gamedataStatType {
  Health = 0
}

public enum gameStatModifierType {
  Additive = 0
}

public enum gamedataAttackType {
  Invalid = 0,
  Hack = 1,
  Melee = 2,
  Ranged = 3
}

public enum hitFlag {
  QuickHack = 0
}

public native class GameObject {
  public native func GetGame() -> GameInstance;
  public native func GetEntityID() -> EntityID;
  public native func IsPlayer() -> Bool;
}

public native class ScriptableSystem {}

public native class PlayerPuppet extends GameObject {
  public native func IsReplacer() -> Bool;
  protected cb func OnGameAttached() -> Bool {
    return false;
  }
}

public native class NPCPuppet extends GameObject {
  public native func IsCharacterPolice() -> Bool;
  public native func IsPlayerCompanion() -> Bool;
  public native func IsCharacterCivilian() -> Bool;
  public native func GetLastHitAttackType() -> gamedataAttackType;
  public native func HasLastHitFlag(flag: hitFlag) -> Bool;
  protected cb func OnDeath(evt: ref<gameDeathEvent>) -> Bool {
    return false;
  }
}

public native class gameDeathEvent {
  public native let instigator: ref<GameObject>;
}

public native class ScriptableSystemsContainer {
  public native func Get(name: CName) -> ref<ScriptableSystem>;
}

public native class StatsSystem {
  public native func AddModifier(id: StatsObjectID, modifier: ref<gameStatModifierData>);
  public native func RemoveModifier(id: StatsObjectID, modifier: ref<gameStatModifierData>);
}

public native class Blackboard {
  public native func SetVariant(id: TweakDBID, value: Variant, signal: Bool);
}

public native class BlackboardSystem {
  public native func Get(id: TweakDBID) -> ref<Blackboard>;
  public native func Get(definition: UINotificationsBlackboardDef) -> ref<Blackboard>;
}

public native struct UINotificationsBlackboardDef {
  public native let OnscreenMessage: TweakDBID;
}

public native class BlackboardDefinitions {
  public native let UI_Notifications: UINotificationsBlackboardDef;
}

public struct SimpleScreenMessage {
  public let isShown: Bool;
  public let duration: Float;
  public let message: String;
}

public abstract class RPGManager {
  public static func CreateStatModifier(
    stat: gamedataStatType,
    modifierType: gameStatModifierType,
    value: Float
  ) -> ref<gameStatModifierData> {
    return null;
  }
}

public native struct GameInstance {
  public static native func GetScriptableSystemsContainer(
    game: GameInstance
  ) -> ref<ScriptableSystemsContainer>;
  public static native func GetStatsSystem(game: GameInstance) -> ref<StatsSystem>;
  public static native func GetBlackboardSystem(game: GameInstance) -> ref<BlackboardSystem>;
}

public native func GetAllBlackboardDefs() -> ref<BlackboardDefinitions>;
public native func IsDefined(value: ref<PlayerPuppet>) -> Bool;
public native func IsDefined(value: wref<PlayerPuppet>) -> Bool;
public native func IsDefined(value: ref<NPCPuppet>) -> Bool;
public native func IsDefined(value: ref<gameDeathEvent>) -> Bool;
public native func IsDefined(value: ref<GameObject>) -> Bool;
public native func IsDefined(value: ref<ScriptableSystem>) -> Bool;
public native func IsDefined(value: ref<gameStatModifierData>) -> Bool;
public native func Equals(a: Int32, b: Int32) -> Bool;
public native func Equals(a: gamedataAttackType, b: gamedataAttackType) -> Bool;
public native func NotEquals(a: Int32, b: Int32) -> Bool;
public native func Clamp(value: Int32, minimum: Int32, maximum: Int32) -> Int32;
public native func Min(a: Int32, b: Int32) -> Int32;
public native func ToString(value: Int32) -> String;
public native func ToVariant(value: SimpleScreenMessage) -> Variant;
public native func Cast(value: Int32) -> Float;
public native func Cast(value: EntityID) -> StatsObjectID;
public native func ArrayClear(value: script_ref<array<EntityID>>);
public native func ArrayContains(value: array<EntityID>, item: EntityID) -> Bool;
public native func ArrayPush(value: script_ref<array<EntityID>>, item: EntityID);
public native func ArraySize(value: array<EntityID>) -> Int32;
public native func ArrayErase(value: script_ref<array<EntityID>>, index: Int32);
public native func OperatorAdd(a: String, b: String) -> String;
public native func OperatorAdd(a: Int32, b: Int32) -> Int32;
public native func OperatorAssignAdd(out left: Int32, right: Int32) -> Int32;
public native func OperatorSubtract(a: Int32, b: Int32) -> Int32;
public native func OperatorMultiply(a: Int32, b: Int32) -> Int32;
public native func OperatorDivide(a: Int32, b: Int32) -> Int32;
public native func OperatorModulo(a: Int32, b: Int32) -> Int32;
public native func OperatorGreater(a: Int32, b: Int32) -> Bool;
public native func OperatorGreaterEqual(a: Int32, b: Int32) -> Bool;
public native func OperatorLessEqual(a: Int32, b: Int32) -> Bool;
public native func OperatorLogicNot(value: Bool) -> Bool;
public native func OperatorLogicAnd(a: Bool, b: Bool) -> Bool;
public native func OperatorLogicOr(a: Bool, b: Bool) -> Bool;
