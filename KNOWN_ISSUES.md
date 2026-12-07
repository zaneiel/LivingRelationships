# Known issues and technical limitations

- The installed prototype passed offline checks. Dialogue visibility, selection, movement, outfit rendering, and restoration are pending in-game testing using the active date save.
- The script accepts a unique nearby Character.Judy actor in a scene while the Glen Judy hangout fact is active. If the actor is unavailable or ambiguous, it leaves appearances alone.
- The outfit option requires the game's nudity setting to allow nudity. New English text is embedded in the scene.
- Check arrival, outfit toggles, leaving while comfortable, scripted interactions, and reloading. The scene requests cleanup before two Judy deactivation paths, and the REDscript also listens for hangout end and player detach. Actual callback ordering needs manual testing.
- Mods that override the same Glen scene resource may conflict.

## Intermittent couch Cuddle option
During manual testing, Cuddle disappeared once after sitting and returned after another Judy dialogue. The vanilla option, entry gates, and selection route match the installed base scene. Vanilla requires both seated flags and an inactive default conversation, and another Judy conversation path clears the default conversation flag. The cause in the reported session is unconfirmed.

## v0.0.2 deployment blockers

The original Judy entrance teleports to its authored start and launches parallel cinematic behavior. An early call to the vanilla branch would violate the movement requirements. A safe couch/workspot exit, navigation to the verified offset, player arrival and timeout, and cleanup of interrupted approach requests still need verification. The existing return spline does not establish an approach path from every idle location.
