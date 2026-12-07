module LivingRelationships

public class GlenDanceApproach extends DelayCallback {
  private let player: wref<PlayerPuppet>;
  private let judy: wref<NPCPuppet>;
  private let controller: wref<AIHumanComponent>;
  private let walkCommand: ref<AIMoveToCommand>;
  private let judyStart: Vector4;
  private let playerMark: Vector4;
  private let judyMark: Vector4;
  private let ticks: Int32;
  private let timer: DelayID;
  private let scheduled: Bool;
  private let moved: Bool;

  public final func Start(player: wref<PlayerPuppet>, judy: wref<NPCPuppet>) -> Bool {
    if !IsDefined(judy) {
      return false;
    }

    let game: GameInstance = player.GetGame();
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
    let workspots: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(game);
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
    if !IsDefined(this.judy) || !IsDefined(this.controller)
      || Vector4.Distance(this.player.GetWorldPosition(), this.playerMark) > 14.0
      || quests.GetFact(n"mq055_04_intimate_action_on") != 0
      || this.ticks >= 180 {
      this.Cancel(quests.GetFact(n"mq055_04_intimate_action_on") == 0);
      quests.SetFact(n"livingrelationships_glen_dance", 3);
      return;
    }

    let workspots: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(game);
    if !workspots.IsActorInWorkspot(this.judy) {
      let judyDistance: Float = Vector4.Distance(this.judy.GetWorldPosition(), this.judyMark);
      if judyDistance <= 0.55 {
        this.StopWalk();
        if !workspots.IsActorInWorkspot(this.player)
          && Vector4.Distance(this.player.GetWorldPosition(), this.playerMark) <= 0.85 {
          quests.SetFact(n"livingrelationships_glen_dance", 2);
          return;
        }
      } else if !IsDefined(this.walkCommand) {
        this.walkCommand = this.WalkTo(this.judyMark);
        this.moved = IsDefined(this.walkCommand);
        if !IsDefined(this.walkCommand) {
          this.Cancel(false);
          quests.SetFact(n"livingrelationships_glen_dance", 3);
          return;
        }
      }
    }
    this.ticks += 1;
    this.Schedule();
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
