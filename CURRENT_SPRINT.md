# v0.0.2 — Dance With Me

The working v0.0.1 baseline is tagged at 26ee3ad locally and on GitHub. The deployed baseline matched its receipt after investigation.

During a Judy hangout at The Glen, offer “Dance with me.” at eligible Judy dialogue hubs. Accept one request at a time. Judy should exit her idle naturally and walk to the authored dance position. V follows manually. Start the original dance once both are positioned, and use the vanilla music and end sequence. Cancel pending requests on timeout, leaving, or hangout end. Preserve the outfit choices and vanilla interactions.

The original branch cannot be routed directly from these hubs. Judy's authored dance entrance starts with TeleportToStart, and V's cinematic starts in parallel. Before packaging, verify an independent workspot exit and walk to the authored position, player arrival checks, and a handoff that skips the teleport and retains original dance cleanup. See ARCHITECTURE.md and KNOWN_ISSUES.md.

No v0.0.2 gameplay files have been deployed. The test plan retains the baseline checks and lists the new manual checks.
