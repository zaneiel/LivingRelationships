# Changelog
## 2026-12-06 — v0.0.1 development
- Initialized the local Git project and documented scope and acceptance.
- Verified Steam build and inspected the installed hangout scene, phase, and Judy appearance resources.
- Added a fail-closed installer and hash-checked rollback for the planned archive payload.
- Gameplay release remains pending.
- Verified the deploy/backup/rollback cycle against an isolated install fixture, including collision, missing dependency, and changed-file handling. Verified missing-release refusal against the real installation.
- Expanded the planned outfit toggle to the existing Judy interaction hubs at The Glen.
- Added and compiled the appearance capture and restore component, including with LetterOfTheLaw, and traced the Glen scene choices.
- Added the compiled Glen selection receiver, fact-based cleanup and player-detach fallback. Identified the scene custom-event serialization failure.

## 2026-12-07 — v0.0.1 manual-test deployment
- Replaced the custom event experiment with a native scene fact bridge and added outfit choices to nine Judy interaction hubs.
- Verified the scene round trip and compiled the packaged REDscript with LetterOfTheLaw.
- Installed the two-file prototype after backing up 37 save folders. In-game checks are pending.
- Fixed CName comparisons rejected by the game compiler. Compiled the packaged fix and LetterOfTheLaw with the installed SCC in an isolated copy and updated the deployed script.
- Fixed blank outfit choices by adding their matching string IDs to the English quest localization resource. User confirmed the outfit interaction worked before the text fix.
- Recorded a positive manual smoke test on the Glen date save. The intermittent Cuddle prompt recovered during the session and was classified as minor by the user.

## v0.0.2 — Dance With Me development
- Tagged and pushed the tested v0.0.1 baseline.
- Traced the original dance, music, placement and return flow. Identified the teleporting entrance and parallel player cinematic that prevent using the original choice as a direct route.
- Implemented and deployed the v0.0.2 manual-test prototype. The replacement skips the teleporting entrance and uses the authored dance and music after the approach.
- Verified the installed compiler against the exact script payload, round-tripped both archive resources, and checked all nine preexisting outfit routes.
- Backed up 37 save folders before installing. Gameplay acceptance is pending.
- Revised the dance arrival gate after the first in-game test. Judy reached the dance area but the dance did not begin. The gate now accepts nearby floor positions and the vanilla dance-choice area.
- Added a Judy-bound Start dancing fallback after approach arrival. The scene now polls for arrival and retains automatic initiation.
- Restored the verified v0.0.1 package after the fallback build produced an in-game crash. Retained the v0.0.2 package and local crash report for investigation.
- After the user pinpointed the crash to selecting Dance with me, restored the prior scene archive for an isolation build. Kept only approach-side arrival changes and added short status messages for the retest.
- Added an explicit fresh Judy dance workspot start after the custom transition.
- Kept Dance with me on Judy conversation pages and blocked seated or workspot-bound starts. The outfit choices and vanilla Cuddle remain on their existing hubs.
- Reopened Judy conversation via its vanilla entry after custom dance completion or cancellation. Retained status messages.
- Route the custom Stop dancing choice and natural timeout through one guarded native exit.
- Removed the custom Judy workspot time cap and looped her vanilla dance sequence until the shared dance exit.
