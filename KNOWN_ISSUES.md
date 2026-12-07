# Known issues and technical blockers
- The Glen scene contains multiple choice hubs and shares the resource across romance partners. The exact Judy idle hub, option selection behavior, and safe re-entry path still need verification.
- The installed assets establish Judy's vanilla appearance identifiers. Live actor binding, capture of her current appearance, and the effect of switching on ongoing scene animation remain unverified.
- V's standalone visual override and exact restoration across equipped clothing, wardrobe state, and scripted interactions are unverified. The vanilla shower scene alone does not establish a safe free-roam API.
- The hangout phase exposes a Judy active fact, but that fact alone cannot prove conversation availability or pre-detach cleanup ordering. Restoration must cover leave, cancel, completion, and save/load.
- No in-game tests were run. Do not package a placeholder or deploy before verifying these contracts.
