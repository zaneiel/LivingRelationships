module LivingRelationships

struct GarmentAppearance {
  public let slot: TweakDBID;
  public let item: ItemID;
  public let appearance: CName;
}

// Owned by the hangout integration for the lifetime of a single appearance change.
public class HangoutAppearance extends IScriptable {
  private let player: wref<PlayerPuppet>;
  private let judy: wref<NPCPuppet>;
  private let judyAppearance: CName;
  private let garments: [GarmentAppearance];
  private let active: Bool;

  public final func Apply(player: wref<PlayerPuppet>, judy: wref<NPCPuppet>) -> Bool {
    if this.active || !IsDefined(player) || !IsDefined(judy) || judy.GetRecordID() != t"Character.Judy" {
      return false;
    }
    let equipment: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(player);
    if !IsDefined(equipment) || equipment.IsBuildCensored() {
      return false;
    }

    let originalJudy: CName = judy.GetCurrentAppearanceName();
    if !IsNameValid(originalJudy) || Equals(originalJudy, n"judy_nude") {
      return false;
    }

    let transaction: ref<TransactionSystem> = GameInstance.GetTransactionSystem(player.GetGame());
    let slots: [TweakDBID] = [
      t"AttachmentSlots.Head", t"AttachmentSlots.Face",
      t"AttachmentSlots.InnerChest", t"AttachmentSlots.OuterChest",
      t"AttachmentSlots.Legs", t"AttachmentSlots.Feet", t"AttachmentSlots.Outfit",
      t"AttachmentSlots.UnderwearTop", t"AttachmentSlots.UnderwearBottom"
    ];
    let snapshot: [GarmentAppearance];
    for slot in slots {
      let item: ref<ItemObject> = transaction.GetItemInSlot(player, slot);
      if IsDefined(item) {
        let garment: GarmentAppearance;
        garment.slot = slot;
        garment.item = item.GetItemID();
        garment.appearance = transaction.GetItemAppearance(player, garment.item);
        if !IsNameValid(garment.appearance) {
          return false;
        }
        if NotEquals(garment.appearance, n"empty_appearance_default") {
          ArrayPush(snapshot, garment);
        }
      }
    }

    this.player = player;
    this.judy = judy;
    this.judyAppearance = originalJudy;
    this.garments = snapshot;
    this.active = true;

    for garment in snapshot {
      transaction.ChangeItemAppearanceByName(player, garment.item, n"empty_appearance_default");
    }
    judy.PrefetchAppearanceChange(n"judy_nude");
    judy.ScheduleAppearanceChange(n"judy_nude");
    return true;
  }

  public final func Restore() -> Void {
    if !this.active {
      return;
    }

    if IsDefined(this.player) {
      let transaction: ref<TransactionSystem> = GameInstance.GetTransactionSystem(this.player.GetGame());
      for garment in this.garments {
        let item: ref<ItemObject> = transaction.GetItemInSlot(this.player, garment.slot);
        if IsDefined(item) && item.GetItemID() == garment.item
          && Equals(transaction.GetItemAppearance(this.player, garment.item), n"empty_appearance_default") {
          transaction.ChangeItemAppearanceByName(this.player, garment.item, garment.appearance);
        }
      }
    }
    if IsDefined(this.judy) {
      this.judy.PrefetchAppearanceChange(this.judyAppearance);
      this.judy.ScheduleAppearanceChange(this.judyAppearance);
    }

    ArrayClear(this.garments);
    this.player = null;
    this.judy = null;
    this.active = false;
  }
}
