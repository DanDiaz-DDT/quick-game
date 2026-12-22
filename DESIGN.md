# Design: Bologna Survivors (working title)

A birthday present for Leo, ready to send on **29 December 2026**. Items marked *(proposed)* are
Claude's suggestions that Daniel hasn't confirmed yet.

**Status (22 December 2026):** second version published: a stronger Leo, more chaos, new attacks and
an introduction for every friend and boss. Everybody is drawn from photos except Aspen (from a
description), the lines are Daniel's or approved by him, and the birthday message is in. Still to do:
a play-through on a real iPhone.

## Concept
A 2D survivors-like. Leo runs around under Bologna's porticoes while his guitar attacks by
itself; his Erasmus friends join him or try to stop him. Goofy, absurd, full of in-jokes, and it
ends with his birthday party. Original characters, names and art only.

## Core loop
Move to dodge → the guitar attacks on its own → beaten enemies drop XP → level up and pick 1 of
3 cards → stronger, but the crowd grows. Bosses break up the run; beating the last one starts
the party.

- **Attack:** Leo shoots music notes at the nearest enemies and sends out sound waves, both from the
  start. Upgrades make the notes explode (Feedback), the waves echo (Encore) and Leo play a solo in
  every direction (Guitar solo). Leo should feel strong: a won run is around 12,000 kills.
- **Power-ups:** lying on the floor now and then. Spritz (everyone plays more than twice as fast and
  nothing hurts Leo for 7 seconds), amp (one wave that hits the whole screen), espresso (health),
  golden pick (all XP). Giants always drop one.
- **Chaos:** pigeon and cinnamon bun rain, stampedes, giants, big silly words, a disco floor. More often every minute.
- **Cards:** better guitar, friends joining or getting stronger, and a few silly items (espresso,
  climbing chalk). Friends take the place of extra weapons.
- **Introductions:** the first time a friend joins, and before every boss, the game stops for a little
  act of 3 to 4 seconds. A tap skips it. Then friends run in from outside the picture, and bosses
  fall out of the sky.
- **Bosses:** fight with a health bar while the crowd keeps coming. Each has a shortest fight length, so
  a very strong Leo doesn't end it in two seconds.
- **Losing:** back to the start, no continues. Satisfying but not super hard; the difficulty is
  tuned while building.
- **Ending:** the fight stops and friends and enemies gather around a cake in the piazza. The lamps
  turn into party lights and a personal message from Daniel appears.

## Cast
The friends' attacks and "best couple in Erasmus" are Daniel's ideas. Everything else in the last
two columns was made up by Claude *(proposed)*.

| Who | Role | What they do | Introduction |
|---|---|---|---|
| Leo | player | guitar; climbing and music upgrades. Shaggy brown hair with a fringe, moustache, navy fleece with red shoulders and a red chest stripe | none |
| Mati | friend, always joins at 1:00 | a comedy dictator: tortellini guards march around Leo, and with every shout ("PUSSY POWER!", "GIVE ME SWEETS!", Daniel's lines) a giant stamp falls on the crowd. Heals Leo a little | from a balcony: "LEONARDO! RUB MY FEET!" (Daniel's line) |
| Filippo | friend, by card | a basketball that hops from enemy to enemy and ends with a dunk | dribbles in and scores from far away |
| Gary | friend, by card | throws memes: "Do you know that meme?", "Are you farting?", "Will you fart?", "FART FART FART FART!", "I love this meme!" (Daniel's lines). Everyone near stops to look, then it explodes. The six memes are our own drawings | covers the wall with memes |
| Davide | friend, by card | carves through the crowd on a snowboard and leaves deep snow that slows everyone | comes down a mountain and does a 360 |
| Nick | special enemy | pulls his fist back as a warning, then punches. Shouts "SCHEISSE!" when beaten (Daniel's idea) | none |
| Krathing | special enemy | keeps a distance and throws bottles (Daniel's idea) | none |
| Hannah | special enemy | stays behind the crowd and cheers with a megaphone: everyone near her runs faster (Daniel left the choice open) | none |
| Paul and Aspen | boss 1, a duo from the choir (Daniel's idea); Paul is French, Aspen Swedish | they sing: streams, chords and rings of notes, a duet together, and Aspen taps her cane so circles explode around Leo. Beat one and the other shouts "NON, MON AMOUR!" / "NEJ! MY LOVE!" and gets angry | "BONJOUR!", "HEJ!" and a duet: "BEST COUPLE IN ERASMUS" (they are not a couple, that is the joke) |
| Shuvro | boss 2 | rich, and the main character (Daniel's idea): spotlights that explode, banknotes, pigeon bodyguards in suits ("SECURITY!"), a storm of coins when angry ("DO YOU KNOW WHO I AM?!") | walks in under a spotlight while cameras flash: "NICE GAME." "I'LL BUY IT." |
| Daniel | final boss | glitches to another place, shoots bugs and spirals, copies and pastes a crowd | types himself into the game: "IT WORKS ON MY MACHINE.", then his catchphrase, bleeped because the site is public |
| Pigeons | the crowd from the start (Daniel's pick) | pigeon (normal), diver (fast), bread thief (tough), Pizza King (giant) | none |
| Swedish fika | joins the crowd at 3:00, as if Aspen brought it (Daniel's idea) | kanelbulle (normal), chokladboll (fast), semla (tough), prinsesstårta (giant); same strength as the pigeons | none |

Mati's dictator is generic on purpose: hearts, medals and a silly hat, no real person, symbols or
slogans, because the site is public.

Nicknames or first names only, harmless jokes, no photos: the site and the code are public.

## A run: about 10 minutes
| Time | What happens |
|---|---|
| 0:00 | Leo alone against a few pigeons |
| 1:00 | Mati always joins, in every run |
| 1:00 on | Filippo, Gary and Davide turn up as level-up cards (they can come earlier too). Nick appears from 1:35, Krathing from 2:15, Hannah from 3:45 |
| 3:00 | Boss: Paul and Aspen |
| 6:00 | Boss: Shuvro |
| 9:00 | Final boss: Daniel, then the birthday party or endless mode |

**Endless mode:** see "Minimap, endless mode and leaderboard" below.

**Secret test menu:** tap the moon on the title screen five times. It jumps to any boss or straight
to the party; those runs don't count for the best time. Daniel can also use it if Leo doesn't win
on the day.

**Difficulty:** tuned with a bot that plays whole runs (`scenes/dev/autopilot.tscn`); it wins
about half of them (3 of the last 5). That is only a starting point, real thumbs decide.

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
- Bosses are about twice that size, with their name on screen.
- Few animation frames: 2 to 4 for walking.

## Language
English, with Italian and Bolognese bits for the jokes.

## Scope for v1
**In:** one map, the cast above, 17 cards (13 upgrades and 4 friends), the birthday ending, music and sound effects,
best time saved, minimap, endless mode and the online leaderboard (asked for on 22 December).

**Out:** character select, more maps, permanent upgrades between runs.

**If time runs short, cut in this order** *(proposed)*: number of upgrades, special attacks of
Nick/Krathing/Hannah, Shuvro's own attack pattern, run length. Never cut: Mati, the Daniel
fight, the party.

## Checkpoints *(proposed)*
Each one ends with something to play and Daniel's ok.

| # | Result | Target |
|---|---|---|
| 1 | Demo: the whole run is playable from start to party | done 21 Dec, Daniel likes it |
| 2 | First test on a real iPhone; fix what feels wrong | 22 Dec |
| 3 | Friends' attacks and introductions (built 21 Dec, waiting for Daniel's ok); everyone drawn from photos, real jokes | 24 Dec |
| 4 | Better animations, style and effects | 26 Dec |
| 5 | Birthday message, final music and sounds | 27 Dec |
| 6 | Only testing and balancing, on a real iPhone | 28 Dec |

## Minimap, endless mode and leaderboard
Decided with Daniel on 22 December 2026, after a friend who is new to games lost sight of the bosses.

| Decision | Choice | Why |
|---|---|---|
| Minimap place | top right, under the pause button and the boss bar | a thumb never covers it |
| Minimap content | Leo, bosses, the whole crowd, special enemies, power-ups, buildings | Daniel's pick |
| Finding bosses | a big arrow with the name at the edge of the screen for every boss out of sight | works for people who don't look at the map |
| Minimap technique | one small painted picture, 8 times per second | a second camera would draw the game twice on a phone |
| After Daniel | choose: party now, or keep playing. The party always comes at the end, also after losing or quitting | Leo can't miss the birthday message |
| Endless bosses | one every 2 minutes: Paul and Aspen, Shuvro, Daniel; then two groups together; then everybody. Stronger every time, no introductions | "total chaos" |
| Ranking | time survived, then enemies beaten; one entry per phone, the best run | easy to understand |
| Names | typed once after the first run, 10 letters, own letter buttons; rude words refused | phone keyboards are unreliable inside browser games |
| Old scores | stay in the list for the birthday | Leo sees what to beat |
| Service | Cloudflare Pages function and database, `server/leaderboard/` | free, Daniel's own account |

Without internet the game works as before; the best run is sent the next time. The service refuses
impossible runs, but a browser game can always be cheated: wrong entries are removed by hand.
Endless difficulty: the bot lasts between 14 and 25 minutes.

## The piazza
Piazza Maggiore, endless (Daniel's pick). Every run starts between San Petronio, half marble and half
bare brick, and Neptune. Further out: the Two Towers, the palace with the clock, porticoes and cafés at
random. A third of the squares stay empty, because the bot lost far more runs when buildings got in Leo's way.
