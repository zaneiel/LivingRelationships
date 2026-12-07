# Known issues and technical limitations

- The installed prototype passed offline checks. Dialogue visibility, selection, movement, outfit rendering, and restoration are pending in-game testing using the active date save.
- The script accepts a unique nearby Character.Judy actor in a scene while the Glen Judy hangout fact is active. If the actor is unavailable or ambiguous, it leaves appearances alone.
- The outfit option requires the game's nudity setting to allow nudity. New English text is embedded in the scene.
- Check arrival, outfit toggles, leaving while comfortable, scripted interactions, and reloading. The scene requests cleanup before two Judy deactivation paths, and the REDscript also listens for hangout end and player detach. Actual callback ordering needs manual testing.
- Mods that override the same Glen scene resource may conflict.

## Intermittent couch Cuddle option
During manual testing, Cuddle disappeared once after sitting and returned after another Judy dialogue. The vanilla option, entry gates, and selection route match the installed base scene. Vanilla requires both seated flags and an inactive default conversation, and another Judy conversation path clears the default conversation flag. The cause in the reported session is unconfirmed.

## v0.0.2 runtime checks

- This prototype is verified offline. Whether the game resolves the scene anchor in Judy's live entity context, releases her idle workspot smoothly, and executes the approved navigation route must be confirmed on the active date save.
- If the marker cannot be resolved, actor identity is ambiguous, or navigation cannot start, the request fails without starting the dance or music. A request also expires after 45 seconds. The current leave check uses a 14-meter radius from V's authored dance mark.
- On a canceled approach, Judy can be directed back to her prior position if the mod had already started moving her. Confirm the vanilla scene resumes her idle, especially for couch starts and cancellations.
- Check alignment, automatic timing, the original music and return behavior, and save/reload with an active approach. The compiled graph does not prove those runtime behaviors.
- First in-game test confirmed Judy stands and walks to the dance area. The dance did not start. A revised arrival check is installed and needs a retest.
- The original dance prompt has a vanilla cuddle prerequisite and is suppressed during the mod-owned approach. The new Start dancing fallback has its own availability checks. Its display and activation need an in-game retest.
- The fallback build compiled at launch, then Cyberpunk reported a native access violation reading address 0x10. The local report does not identify a function or reproduction step. The tested v0.0.1 package was restored.
- The crash occurred immediately upon choosing Dance with me, before the fallback appeared. The current isolation build uses the prior scene graph and has no manual fallback. The status text distinguishes Judy arrival, V arrival, and a handoff that signals start without playing.
- V danced in the latest user test while Judy stayed in standing idle. The revised workspot start is installed and needs a retest.
- The couch Cuddle hub requires V to be seated and can coexist with an actor conversation hub. The dance option is now limited to Judy conversation pages. Verify this removes the duplicate and preserves free movement.
