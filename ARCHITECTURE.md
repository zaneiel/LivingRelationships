# Architecture

## Verified installation
Steam app 1091500 at `D:\SteamLibrary\steamapps\common\Cyberpunk 2077`. Executable product version 2.5, file version 3.0.5813403, Steam build 26161058. Phantom Liberty depot 2138330 is installed. `r6\scripts\LetterOfTheLaw\LetterOfTheLaw.reds` is present and the current redscript log records successful compilation. Standard RED4ext and Cyber Engine Tweaks plugin directories and REDmod tooling were absent. The REDmod and legacy mod directories had no detected payloads.

## Local asset evidence
- WolvenKit CLI 10.0.0-beta.1 extracted and serialized the installed resources outside the game. [WolvenKit releases](https://github.com/WolvenKit/WolvenKit/releases/)
- `base\quest\minor_quests\mq055\phases\mq055_apartment_heywood.questphase` references `base\quest\minor_quests\mq055\scenes\mq055_04_heywood.scene`, the `#mq055_tr_heywood_apartment` and `#mq055_tr_heywood_apartment_area` triggers, and the fact `mq055_02_heywood_judy_active`. The scene has an existing `Character.Judy` actor with scene identifier `a_mq055_04_heywood_judy` and default appearance `judy_default`. The vanilla scene already switches the existing actor through questCharacterManagerVisuals_ChangeEntityAppearance nodes, including judy__q203__shower and judy__mq055__apartment_01. Choices are serialized as `scnChoiceNode` with linked screenplay options.
- Judy's quest template `base\quest\secondary_characters\judy.ent` and main NPC template `base\characters\entities\main_npc\judy.ent` map entity appearance `judy_nude` to definition `nude` in `base\characters\appearances\main_npc\judy.app`. The scene default does not prove the current live appearance.
- The vanilla epilogue shower scene `base\quest\main_quests\epilogue\q203\scenes\q203_02_shower.scene` sends a DisableVisualOverride event to WardrobeManager with blockReequipping set. The paired override lifecycle and restoration behavior in a free-roam hangout still need verification.

## Scene and appearance lifecycle

The Python patcher extends nine existing Judy interaction hubs with conditional choices and links them to stock quest fact-setting nodes. It routes each new action back to its original hub. The custom facts are prefixed livingrelationships_glen and vanilla quest facts are read-only. The stock fact bridge avoids the failed custom-event serialization route. The mod adds cleanup requests immediately before the two identified Judy scene-deactivation transitions.

GlenOutfitSession handles requests and requires exactly one nearby Character.Judy actor in a scene. HangoutAppearance snapshots attached item appearance names and Judy's current appearance. It uses vanilla empty_appearance_default and judy_nude and avoids issuing unequip requests. Cleanup listens for the Glen Judy active fact to clear and runs before PlayerPuppet detach as a fallback. Runtime behavior is pending the manual acceptance test.

## Installed payload and rollback

- archivepcmodLivingRelationships.archive contains the modified Glen scene and its English quest localization resource.
- r6scriptsLivingRelationshipsLivingRelationships.reds contains the combined project REDscript source.
- The local deployment receipt records hashes and the verified save backup. Rollback.ps1 removes the two tracked files with the game closed and retains the save backup.
