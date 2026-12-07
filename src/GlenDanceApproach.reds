module LivingRelationships

public class GlenDanceApproach extends DelayCallback {
  private let player: wref<PlayerPuppet>;
  private let judy: wref<NPCPuppet>;
  private let controller: wref<AIHumanComponent>;
  private let walkCommand: ref<AIMoveToCommand>;
  private let judyStart: Vector4;
  private let playerMark: Vector4;
  private let danceChoiceCenter: Vector4;
  private let judyMark: Vector4;
  private let ticks: Int32;
  private let timer: DelayID;
  private let scheduled: Bool;
  private let moved: Bool;
  private let arrived: Bool;

  public final func Start(player: wref<PlayerPuppet>, judy: wref<NPCPuppet>) -> Bool {
    if !IsDefined(judy) {
      return false;
    }

    let game: GameInstance = player.GetGame();
    let workspots: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(game);
    let quests: ref<QuestsSystem> = GameInstance.GetQuestsSystem(game);
    if workspots.IsActorInWorkspot(player) || quests.GetFact(n"mq055_04_player_sits") != 0 {
      return false;
    }
    let origin: Transform;
    let names: [CName];
    let sceneRef: EntityReference = CreateEntityReference("#mq055_04_sm_heywood", names);
    let marker: GlobalNodeRef = ResolveNodeRefWithEntityID(sceneRef.reference, judy.GetEntityID());
    if !GameInstance.GetNodeTransform(game, marker, origin) {
      marker = ResolveNodeRef(sceneRef.reference, Cast<GlobalNodeRef>(GlobalNodeID.GetRoot()));
      if !GameInstance.GetNodeTransform(game, marker, origin) {
        return false;
      }
    }

    // Authored root-motion offsets of the Judy and V dance transitions.
    this.judyMark = Transform.TransformPoint(origin, Vector4(-1.84419823, -3.76389003, 0.260009766, 1.0));
    this.playerMark = Transform.TransformPoint(origin, Vector4(-0.846438348, -4.51453114, 0.255195618, 1.0));
    // Center of the vanilla [Dance] interaction volume in this same scene.
    this.danceChoiceCenter = Transform.TransformPoint(origin, Vector4(-1.39563, -4.57086182, 0.393905997, 1.0));
    if Vector4.Distance(judy.GetWorldPosition(), this.judyMark) > 14.0
      || Vector4.Distance(player.GetWorldPosition(), this.playerMark) > 14.0 {
      return false;
    }

    this.controller = judy.GetAIControllerComponent();
    if !IsDefined(this.controller) {
      return false;
    }
    this.player = player;
    this.judy = judy;
    this.judyStart = judy.GetWorldPosition();
    if workspots.IsActorInWorkspot(judy) {
      workspots.SendSlowExitSignal(judy, n"None", false);
    }
    this.Schedule();
    return true;
  }

  public final func Call() -> Void {
    this.scheduled = false;
    if !IsDefined(this.player) {
      this.Cancel(false);
      return;
    }
    let game: GameInstance = this.player.GetGame();
    let quests: ref<QuestsSystem> = GameInstance.GetQuestsSystem(game);
    if quests.GetFact(n"livingrelationships_glen_dance") != 1
      || quests.GetFact(n"mq055_02_heywood_judy_active") != 1 {
      this.Cancel(false);
      return;
    }
    if this.ticks >= 180 {
      this.ShowStatus(this.arrived ? "Dance canceled. V did not reach the dance position." : "Dance canceled. Judy did not reach the dance position.");
      this.Cancel(true);
      quests.SetFact(n"livingrelationships_glen_dance", 3);
      return;
    }
    if !IsDefined(this.judy) || !IsDefined(this.controller)
      || Vector4.Distance(this.player.GetWorldPosition(), this.playerMark) > 14.0
      || quests.GetFact(n"mq055_04_intimate_action_on") != 0
      {
      this.Cancel(quests.GetFact(n"mq055_04_intimate_action_on") == 0);
      quests.SetFact(n"livingrelationships_glen_dance", 3);
      return;
    }

    let workspots: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(game);
    let judyPosition: Vector4 = this.judy.GetWorldPosition();
    let standing: Bool = !workspots.IsActorInWorkspot(this.judy);
    let walkedToMark: Bool = IsDefined(this.walkCommand)
      && Equals(this.controller.GetCommandState(this.walkCommand), AICommandState.Success);
    if !this.arrived && ((standing && this.IsNearMark(judyPosition, this.judyMark, 0.95))
      || (walkedToMark && this.IsNearMark(judyPosition, this.judyMark, 1.60))) {
      this.arrived = true;
      this.StopWalk();
      this.ShowStatus("Judy is ready. Walk up to her to dance.");
    }
    if this.arrived {
      this.TryStartDance();
      if quests.GetFact(n"livingrelationships_glen_dance") == 2 {
        return;
      }
    } else if standing && !IsDefined(this.walkCommand) {
      this.walkCommand = this.WalkTo(this.judyMark);
      this.moved = IsDefined(this.walkCommand);
      if !this.moved {
        this.Cancel(false);
        quests.SetFact(n"livingrelationships_glen_dance", 3);
        return;
      }
    }
    this.ticks += 1;
    this.Schedule();
  }

  private final func TryStartDance() -> Void {
    if !this.arrived || !IsDefined(this.player) || !IsDefined(this.judy) {
      return;
    }
    let game: GameInstance = this.player.GetGame();
    let quests: ref<QuestsSystem> = GameInstance.GetQuestsSystem(game);
    if quests.GetFact(n"livingrelationships_glen_dance") != 1
      || quests.GetFact(n"mq055_02_heywood_judy_active") != 1
      || quests.GetFact(n"mq055_04_intimate_action_on") != 0
      || GameInstance.GetWorkspotSystem(game).IsActorInWorkspot(this.player) {
      return;
    }
    let playerPosition: Vector4 = this.player.GetWorldPosition();
    let judyPosition: Vector4 = this.judy.GetWorldPosition();
    if !this.IsNearMark(judyPosition, this.judyMark, 1.60) {
      return;
    }
    let nearJudy: Bool = this.IsNearMark(playerPosition, judyPosition, 1.65);
    if nearJudy || this.IsNearMark(playerPosition, this.playerMark, 1.25)
      || this.IsNearMark(playerPosition, this.danceChoiceCenter, 1.0) {
      this.ShowStatus("Starting the dance.");
      quests.SetFact(n"livingrelationships_glen_dance", 2);
    }
  }

  public final func Cancel(returnToIdle: Bool) -> Void {
    if this.scheduled && IsDefined(this.player) {
      GameInstance.GetDelaySystem(this.player.GetGame()).CancelDelay(this.timer);
      this.scheduled = false;
    }
    this.StopWalk();
    if returnToIdle && this.moved && IsDefined(this.judy) && IsDefined(this.controller) {
      this.WalkTo(this.judyStart);
    }
  }

  private final func ShowStatus(text: String) -> Void {
    let message: SimpleScreenMessage;
    message.isShown = true;
    message.duration = 4.0;
    message.message = text;
    let notifications: ref<UI_NotificationsDef> = GetAllBlackboardDefs().UI_Notifications;
    GameInstance.GetBlackboardSystem(this.player.GetGame()).Get(notifications)
      .SetVariant(notifications.WarningMessage, ToVariant(message), true);
  }

  private final func IsNearMark(position: Vector4, mark: Vector4, radius: Float) -> Bool {
    let dx: Float = position.X - mark.X;
    let dy: Float = position.Y - mark.Y;
    return dx * dx + dy * dy <= radius * radius && AbsF(position.Z - mark.Z) <= 1.1;
  }

  private final func Schedule() -> Void {
    this.timer = GameInstance.GetDelaySystem(this.player.GetGame()).DelayCallback(this, 0.25, false);
    this.scheduled = true;
  }

  private final func StopWalk() -> Void {
    if IsDefined(this.walkCommand) && IsDefined(this.controller) {
      this.controller.CancelCommand(this.walkCommand);
    }
    this.walkCommand = null;
  }

  private final func WalkTo(target: Vector4) -> ref<AIMoveToCommand> {
    let position: WorldPosition;
    let spec: AIPositionSpec;
    WorldPosition.SetVector4(position, target);
    AIPositionSpec.SetWorldPosition(spec, position);
    let command: ref<AIMoveToCommand> = new AIMoveToCommand();
    command.movementTarget = spec;
    command.movementType = moveMovementType.Walk;
    command.ignoreNavigation = false;
    command.finishWhenDestinationReached = true;
    command.desiredDistanceFromTarget = 0.15;
    return this.controller.SendCommand(command) ? command : null;
  }
}
