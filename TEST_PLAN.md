# Manual acceptance
Start with the manual save containing an active Judy date at The Glen. Record V's equipped slots and active wardrobe look before testing.

1. Launch Cyberpunk and load the active date save.
2. Approach Judy while she sits idle on the couch.
3. Verify “Let's get more comfortable.” is offered.
4. Select the choice.
5. Verify both appearances switch and V's equipped slots and wardrobe selection stay intact.
6. Check movement, vanilla conversation, and apartment interactions.
7. Select “Let's get dressed.”
8. Verify both original looks return and equipped items remain intact.
9. Repeat the toggle and verify both choices work reliably.
10. Toggle to comfortable, leave, and verify restoration when the hangout ends and normal behavior afterward.
11. Check that the options are absent outside Judy's Glen hangout and during a scripted interaction. Reload the baseline save and check that no mod state leaks into it.

Record failures with the loaded save, current interaction, and whether vanilla quest progression continued. All gameplay checks are pending.

Check each reachable Judy interaction hub at The Glen when options such as cuddle, kiss, or hug are selectable. Verify that only the choice appropriate to the current outfit state appears. During the scripted interaction, the outfit choice is unavailable and returns when the vanilla choices return.

Couch regression check: load the baseline date save, sit with Judy before choosing an outfit toggle, then check for Cuddle. Repeat after each outfit choice. If Cuddle disappears, record which choice preceded sitting and which interaction brings it back.

## v0.0.2 dance acceptance
1. Load the active Judy save at The Glen. Approach Judy on the couch and select “Dance with me.”
2. Verify she stands and walks to the dance position without a snap. Follow with normal movement controls.
3. Verify the dance starts automatically on arrival and the original track plays. Check that both characters return to normal hangout behavior afterward.
4. Repeat from other eligible dialogue hubs. Verify the option is unavailable during scripted interactions and while a request is pending.
5. Delay arrival, leave during the approach, and end the hangout. Confirm a canceled request cannot start music or dance later.
6. Test both outfit choices and the original hangout interactions before and after dancing.
7. Check save/reload and verify that neither a stale request nor music persists after hangout cleanup.
If automatic dance start does not occur while Judy is waiting at the spot, look at Judy and select “Start dancing.” Verify the dance and original track start. Record whether the prompt appeared.
- Verify Judy performs repeated dance steps while V dances. Use Stop dancing and verify both loops end.
- While V is seated, check that the vanilla Cuddle choice remains and Dance with me is hidden. Stand up and talk to Judy to start the dance.
- After stopping or canceling the dance, walk up to Judy and verify her standard dialogue returns.
- Stop a dance manually while both characters are dancing. Verify both exit, music returns to the hangout mix, Judy talks again, and the old timer does not interrupt the next dance.
- Let a dance run for at least 15 seconds and verify Judy stays on the dance floor. After the exit, check her dialogue at the couch or pool table.
