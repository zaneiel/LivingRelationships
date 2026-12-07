# Architecture

## Verified installation
Steam app 1091500 at `D:\SteamLibrary\steamapps\common\Cyberpunk 2077`. Executable product version 2.5, file version 3.0.5813403, Steam build 26161058. Phantom Liberty depot 2138330 is installed. `r6\scripts\LetterOfTheLaw\LetterOfTheLaw.reds` is present and the current redscript log records successful compilation. Standard RED4ext and Cyber Engine Tweaks plugin directories and REDmod tooling were absent. The REDmod and legacy mod directories had no detected payloads.

## Local asset evidence
- WolvenKit CLI 10.0.0-beta.1 extracted and serialized the installed resources outside the game. [WolvenKit releases](https://github.com/WolvenKit/WolvenKit/releases/)
- `base\quest\minor_quests\mq055\phases\mq055_apartment_heywood.questphase` references `base\quest\minor_quests\mq055\scenes\mq055_04_heywood.scene`, the `#mq055_tr_heywood_apartment` and `#mq055_tr_heywood_apartment_area` triggers, and the fact `mq055_02_heywood_judy_active`. The scene has an existing `Character.Judy` actor with scene identifier `a_mq055_04_heywood_judy` and default appearance `judy_default`. The vanilla scene already switches the existing actor through questCharacterManagerVisuals_ChangeEntityAppearance nodes, including judy__q203__shower and judy__mq055__apartment_01. Choices are serialized as `scnChoiceNode` with linked screenplay options.
- Judy's quest template `base\quest\secondary_characters\judy.ent` and main NPC template `base\characters\entities\main_npc\judy.ent` map entity appearance `judy_nude` to definition `nude` in `base\characters\appearances\main_npc\judy.app`. The scene default does not prove the current live appearance.
- The vanilla epilogue shower scene `base\quest\main_quests\epilogue\q203\scenes\q203_02_shower.scene` sends a DisableVisualOverride event to WardrobeManager with blockReequipping set. The paired override lifecycle and restoration behavior in a free-roam hangout still need verification.

## Intended lifecycle
Bind to the existing scene actor and confirmed Judy-only idle hub. Capture applied appearances before switching and retain enough transient state to restore both reliably. Use a verified visual-only mechanism for V. Keep quest facts read-only and preserve vanilla dialogue routes. Verify cleanup timing before the actor detaches and behavior when loading a save made during an active date.

## Deployment tooling
The scripts support a single planned legacy archive at `archive\pc\mod\LivingRelationships.archive`. The release manifest must provide its SHA-256 and any additional dependency files with exact hashes. The scripts verify the pinned Steam build, refuse collisions and running game processes, snapshot saves with content verification, and record a receipt under `.deploy`. Rollback checks the receipt and installed hash before removing the mod file. Backups remain available for manual recovery. Build outputs belong in `dist`, and a release manifest should only be generated for a verified payload.

For the planned release, dist\release.json uses the keys steamBuild, fileVersion, sha256, and dependencies. Each dependency has a game-relative path and sha256. Run .\Deploy.ps1 from this project with a verified release. Run .\Rollback.ps1 with the game closed to remove the tracked archive. Local tooling and extracted resources are in .work.
