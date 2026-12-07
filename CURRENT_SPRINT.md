# v0.0.2 — Dance With Me

A v0.0.2 isolation build is installed on Steam build 26161058 after a native crash in the fallback build. It reuses the scene archive that previously got Judy walking and changes only the approach script. The fallback prompt is disabled in this build. The tested v0.0.1 source is tagged at 26ee3ad locally and on GitHub. A copy of its install package is retained in .work/v0.0.1-package.

Dance with me appears in nine existing Judy dialogue hubs at The Glen. The new route requests a slow workspot exit and a navigation walk on Judy only. A 45-second approach expires if either participant is unavailable or V moves beyond the approach radius. The vanilla dance starts after both actors reach their authored marks. The original music and dance ending are reused.

The installed game compiler compiled the packaged mods together in isolation. Both archive resources passed CR2W round trips, and the baseline outfit choices and request routes were checked against v0.0.1. The game has not been launched by the development tooling.

Use TEST_PLAN.md for in-game acceptance. Later milestones remain pending.
