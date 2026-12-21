# Design: Bologna Survivors (working title)

A birthday present for Leo, ready to send on **29 December 2026**. Items marked *(proposed)* are
Claude's suggestions that Daniel hasn't confirmed yet.

## Concept
A 2D survivors-like. Leo runs around under Bologna's porticoes while his guitar attacks by
itself; his Erasmus friends join him or try to stop him. Goofy, absurd, full of in-jokes, and it
ends with his birthday party. Original characters, names and art only.

## Core loop
Move to dodge → the guitar attacks on its own → beaten enemies drop XP → level up and pick 1 of
3 upgrades → stronger, but the crowd grows. Bosses break up the run; beating the last one starts
the party.

## Cast
| Who | Role | What they do |
|---|---|---|
| Leo | player | guitar; climbing and music upgrades |
| Mati | friend, joins mid-run | *(needs details)* |
| Filippo, Gary, Davide | friends, join mid-run | *(needs details)* |
| Nick, Krathing, Hannah | enemies | special enemies that turn up in the crowd *(proposed)* |
| Paul and Aspen | boss 1 | fought together, as a duo *(proposed)* |
| Shuvro | boss 2 | *(needs details)* |
| Daniel | final boss | *(needs details)* |
| Tortellini, mortadelle | the crowd | small, weak and many *(proposed)* |

Nicknames or first names only, harmless jokes, no photos: the site and the code are public.

## A run: about 10 minutes
| Time *(proposed)* | What happens |
|---|---|
| 0:00 | Leo alone against a few tortellini |
| 1:00 | Mati always joins, so he is sure to see her |
| 1:00 on | Filippo, Gary and Davide turn up as level-up choices; Nick, Krathing and Hannah start appearing |
| 3:00 | Boss: Paul and Aspen |
| 6:00 | Boss: Shuvro |
| 9:00 | Final boss: Daniel, then the birthday party |

After losing, he can continue from the last boss *(proposed)*: ten minutes is long to repeat, and
he has to be able to reach the party.

## Controls
- **Phone first, upright:** drag a thumb anywhere to move. One thumb is enough.
- **Computer:** the existing Input Map actions (keyboard and gamepad); the view gets wider.
- Leo has an **iPhone**: sound starts only after the first tap, and the layout must not depend on
  full screen (the browser bars stay visible).

## 2D or 3D
2D. `docs/ASSETS.md` (3D models) does not apply.

## Art style
**Retro pixel art** (chosen by Daniel, 21 Dec): dark outlines, a small bright palette, purple night
paving and terracotta porticoes.
- One pixel size everywhere: sprites are never scaled or rotated to odd sizes. Nearest filtering,
  so pixels stay sharp.
- People are drawn larger than the crowd *(proposed)*, about 24x32 pixels, so hair, glasses and
  clothes make each friend recognizable. Each gets one exaggerated feature and their own color.
- Bosses are about twice that size *(proposed)*, with their name on screen.
- Few animation frames: 2 to 4 for walking.

## Language
English, with Italian and Bolognese bits for the jokes.

## Scope for v1
**In:** one map, the cast above, about 10 upgrades, the birthday ending, music and sound effects,
best time saved.

**Out:** character select, more maps, permanent upgrades between runs, online scores.

**If time runs short, cut in this order** *(proposed)*: number of upgrades, special attacks of
Nick/Krathing/Hannah, Shuvro's own attack pattern, run length. Never cut: Mati, the Daniel
fight, the party.

## Checkpoints *(proposed)*
Each one ends with something to play and Daniel's ok.

| # | Playable result | Target |
|---|---|---|
| 1 | Leo walks around the piazza: thumb, keyboard and gamepad | 22 Dec |
| 2 | The guitar attacks, the crowd chases, Leo can lose | 22 Dec |
| 3 | XP and level-up choices. First test on an iPhone | 23 Dec |
| 4 | Friends join; Nick, Krathing and Hannah appear | 24 Dec |
| 5 | Three boss fights | 26 Dec |
| 6 | Birthday party, music, sounds | 27 Dec |
| 7 | Only testing and balancing, on a real iPhone | 28 Dec |
