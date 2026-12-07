module LivingRelationships

@addField(PlayerPuppet)
private let lrAppearance: ref<HangoutAppearance>;

@addField(PlayerPuppet)
private let lrDance: ref<GlenDanceApproach>;

@addField(PlayerPuppet)
private let lrRequestListener: Uint32;

@addField(PlayerPuppet)
private let lrHangoutListener: Uint32;

@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  let quests: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGame());
  quests.SetFact(n"livingrelationships_glen_request", 0);
  quests.SetFact(n"livingrelationships_glen_comfortable", 0);
  quests.SetFact(n"livingrelationships_glen_dance", 0);
  quests.SetFact(n"livingrelationships_glen_dance_judy_ready", 0);
  let customization = GameInstance.GetCharacterCustomizationSystem(this.GetGame());
  quests.SetFact(n"livingrelationships_glen_ready", IsDefined(customization) && customization.IsNudityAllowed() ? 1 : 0);
  this.lrRequestListener = quests.RegisterListener(n"livingrelationships_glen_request", this, n"LrOnGlenRequest");
  this.lrHangoutListener = quests.RegisterListener(n"mq055_02_heywood_judy_active", this, n"LrOnGlenHangoutChanged");
  return result;
}

@wrapMethod(PlayerPuppet)
protected cb func OnDetach() -> Bool {
  let quests: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGame());
  quests.UnregisterListener(n"livingrelationships_glen_request", this.lrRequestListener);
  quests.UnregisterListener(n"mq055_02_heywood_judy_active", this.lrHangoutListener);
  this.LrRestoreGlenOutfits(quests);
  this.LrClearDance(quests);
  quests.SetFact(n"livingrelationships_glen_ready", 0);
  return wrappedMethod();
}

@addMethod(PlayerPuppet)
protected cb func LrOnGlenRequest(value: Int32) -> Bool {
  if value == 0 {
    return true;
  }
  let quests: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGame());
  quests.SetFact(n"livingrelationships_glen_request", 0);
  if value == 2 {
    this.LrRestoreGlenOutfits(quests);
  } else if value == 3 {
    if quests.GetFact(n"livingrelationships_glen_dance") == 1 {
      quests.SetFact(n"livingrelationships_glen_dance_judy_ready", 0);
      this.lrDance = new GlenDanceApproach();
      if !this.lrDance.Start(this, this.LrFindGlenJudy()) {
        this.lrDance = null;
        quests.SetFact(n"livingrelationships_glen_dance", 3);
      }
    }
  } else if value == 4 {
    this.LrClearDance(quests);
  } else if value == 5 && IsDefined(this.lrDance) {
    this.lrDance.TryStartDance(true);
  } else if value == 1 && quests.GetFact(n"mq055_02_heywood_judy_active") == 1 && !IsDefined(this.lrAppearance) {
    let judy: wref<NPCPuppet> = this.LrFindGlenJudy();
    let appearance: ref<HangoutAppearance> = new HangoutAppearance();
    if appearance.Apply(this, judy) {
      this.lrAppearance = appearance;
      quests.SetFact(n"livingrelationships_glen_comfortable", 1);
    }
  }
  return true;
}

@addMethod(PlayerPuppet)
protected cb func LrOnGlenHangoutChanged(value: Int32) -> Bool {
  if value != 1 {
    let quests: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGame());
    this.LrRestoreGlenOutfits(quests);
    this.LrClearDance(quests);
  }
  return true;
}

@addMethod(PlayerPuppet)
private final func LrRestoreGlenOutfits(quests: ref<QuestsSystem>) -> Void {
  if IsDefined(this.lrAppearance) {
    this.lrAppearance.Restore();
    this.lrAppearance = null;
  }
  quests.SetFact(n"livingrelationships_glen_comfortable", 0);
}

@addMethod(PlayerPuppet)
private final func LrFindGlenJudy() -> wref<NPCPuppet> {
  let game: GameInstance = this.GetGame();
  let scene: ref<SceneSystemInterface> = GameInstance.GetSceneSystem(game).GetScriptInterface();
  let judy: wref<NPCPuppet>;
  for entity in GameInstance.GetEntityList(game) {
    let npc: wref<NPCPuppet> = entity as NPCPuppet;
    if IsDefined(npc) && npc.GetRecordID() == t"Character.Judy"
      && Vector4.Distance(this.GetWorldPosition(), npc.GetWorldPosition()) <= 20.0
      && scene.IsEntityInScene(npc.GetEntityID()) {
      if IsDefined(judy) {
        return null;
      }
      judy = npc;
    }
  }
  return judy;
}

@addMethod(PlayerPuppet)
private final func LrClearDance(quests: ref<QuestsSystem>) -> Void {
  if IsDefined(this.lrDance) {
    this.lrDance.Cancel(false);
    this.lrDance = null;
  }
  quests.SetFact(n"livingrelationships_glen_dance", 0);
  quests.SetFact(n"livingrelationships_glen_dance_judy_ready", 0);
}
