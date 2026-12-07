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

## v0.0.2 vanilla dance investigation

- The Glen phase references mq055_04_heywood.scene and binds its origin to #mq055_04_sm_heywood. Scene node 13281 is the world-attached vanilla dance choice. For Judy, its visibility depends on mq055_04_judy_cuddleloop_done or another partner's equivalent fact. It starts Judy dispatch 13333, player scene section 13341, music node 13906, and sequence supervision 14925 in parallel.
- Judy's scene section 13323 contains a root-motion entrance marked TeleportToStart. Its authored start offset is (-0.188889503, -2.41997814, 0.26000616). Judy's subsequent dance transition blends at (-1.84419823, -3.76389003, 0.260009766). V's start animation blends at (-0.846438348, -4.51453114, 0.255195618) with Tier4_FPPCinematic. Those are offsets relative to the scene origin. The vanilla choice's interaction center is (-1.39563, -4.57086182, 0.393905997) with a range of 1.
- Vanilla mixer nodes use mq055_hangouts_dance, mix_mq055_music_up_enable, and mix_mq055_music_up_reset. The end supervisor reaches player exit 13295 and Judy exit 13359. Judy then takes the authored return spline #mq055_04_spl_judy_arcade_to_sofa through node 13461. These nodes should be preserved. The original dance branch should remain available on its vanilla conditions.
- The installed script bundle exposes AIHumanComponent.SendCommand and AIMoveToCommand, as well as the world node transform APIs. Their presence does not establish that a movement command releases this scene-owned idle or how to cancel the handoff without interrupting unrelated scene threads.
- Keep the new selection near the existing fact bridge. Use request-local state for approach, arrival and timeout. Retain native animation and audio finish logic and leave the vanilla progression facts under vanilla scene control.

## v0.0.2 prototype

GlenDanceApproach uses the vanilla scene anchor to transform the authored Judy and V marks into world positions. It asks the workspot subsystem for a slow exit, waits for Judy to leave the workspot, then sends a navigation-enabled walking command. It polls arrival every 250 ms with a 45-second limit. V receives no movement command. The same mod fact bridge coordinates request acceptance, availability, arrival, and cleanup.

The generated scene bypasses the TeleportToStart entrance for the custom route. It uses the original Blend dance transition and a separate copy of the return seating section with Blend placement. The original vanilla route keeps its own animation sections. Both routes share the authored music, sequence supervision, and dance exit nodes. The original dance choice is gated during a mod-owned dance request. The game archive still contains only the Glen scene and its English localization resource.
- The custom Judy workspot uses a mod-owned copy of the vanilla dance resource. Entry 2 loops and the custom scene clears the 10.2-second workspot cap. The underlying vanilla resource remains in place.
