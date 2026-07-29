module SanguineAdaptation

public abstract class SanguineHealthModifier {
  public static func Create(amount: Int32) -> ref<gameStatModifierData> {
    return RPGManager.CreateStatModifier(
      gamedataStatType.Health,
      gameStatModifierType.Additive,
      Cast<Float>(amount)
    ) as gameConstantStatModifierData;
  }

  public static func Add(player: ref<PlayerPuppet>, modifier: ref<gameStatModifierData>) {
    if !IsDefined(player) || !IsDefined(modifier) {
      return;
    };

    GameInstance.GetStatsSystem(player.GetGame()).AddModifier(
      Cast<StatsObjectID>(player.GetEntityID()),
      modifier
    );
  }

  public static func Remove(player: ref<PlayerPuppet>, modifier: ref<gameStatModifierData>) {
    if !IsDefined(player) || !IsDefined(modifier) {
      return;
    };

    GameInstance.GetStatsSystem(player.GetGame()).RemoveModifier(
      Cast<StatsObjectID>(player.GetEntityID()),
      modifier
    );
  }
}

