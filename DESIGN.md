# Design: Bologna Survivors (working title)

A birthday present for Leo, ready to send on **29 December 2026**. Items marked *(proposed)* are
Claude's suggestions that Daniel hasn't confirmed yet.

## Concept
A 2D survivors-like. Leo runs around under Bologna's porticoes while his guitar attacks by
itself; his Erasmus friends join him or try to stop him. Goofy, absurd, full of in-jokes, and it
ends with his birthday party. Original characters, names and art only.

## Core loop
Move to dodge → the guitar attacks on its own → beaten enemies drop XP → level up and pick 1 of
3 cards → stronger, but the crowd grows. Bosses break up the run; beating the last one starts
the party.

- **Attack:** Leo starts by shooting music notes at the nearest enemy; sound waves that spread out
  around him are an upgrade.
- **Cards:** better guitar, friends joining or getting stronger, and a few silly items (espresso,
  climbing chalk). Friends take the place of extra weapons.
- **Bosses:** the game pauses for a second, the name appears huge with a joke line, then the boss
  fights with a health bar while the crowd keeps coming.
- **Losing:** back to the start, no continues. Satisfying but not super hard; the difficulty is
  tuned while building.
- **Ending:** the fight stops and friends and enemies gather around a cake in the piazza. The lamps
  turn into party lights and a personal message from Daniel appears.

## Cast
| Who | Role | What they do |
|---|---|---|
| Leo | player | guitar; climbing and music upgrades. Shaggy brown hair with a fringe, moustache, navy fleece with red shoulders and a red chest stripe |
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
| 1:00 | Mati always joins, in every run |
| 1:00 on | Filippo, Gary and Davide turn up as level-up cards; Nick, Krathing and Hannah start appearing |
| 3:00 | Boss: Paul and Aspen |
| 6:00 | Boss: Shuvro |
| 9:00 | Final boss: Daniel, then the birthday party |

A hidden shortcut opens the ending directly *(proposed)*. It is needed for testing, and Daniel can
use it if Leo doesn't win on the day.

## Controls
- **Phone first, upright:** drag a thumb anywhere to move. One thumb is enough.
- **Computer:** the existing Input Map actions (keyboard and gamepad); the view gets wider.
- Leo has an **iPhone**: sound starts only after the first tap, and the layout must not depend on
  full screen (the browser bars stay visible).

## 2D or 3D
2D. `docs/ASSETS.md` (3D models) does not apply.

## Art style
**Retro pixel art**: dark outlines and a small bright palette. Reference pictures are in
`art_src/look/` (`look_options.png`, `leo_options.png`).
- **Mood:** night, purple paving, terracotta porticoes with warm lamps.
- **Place:** an endless piazza. Leo can walk forever in any direction, passing bits of portico, the
  Neptune fountain and café tables.
- **People:** big heads, true to how each person looks rather than a caricature (Leo is version A).
- **Craziness:** calm at first, more absurd every minute (pop-up words, screen shake, giant food),
  complete brainrot by the final boss.
- One pixel size everywhere: sprites are never scaled or rotated to odd sizes. Nearest filtering,
  so pixels stay sharp.
- People are drawn larger than the crowd, about 32x44 pixels, so hair, glasses and clothes make
  each friend recognizable. Each gets their own color.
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
