# Cat-astrophe

A mouse in a cheese-wedge helmet dodges ever stranger cats that come in from every edge.
Every cat that leaves the screen is a point. Every few points a new kind of cat joins in,
and the old ones get faster. Catnip sends them into a psychedelic trance; the spray bottle
sends them back the way they came. One touch and you're a snack.

TIC-80 (Lua), 1 player. Design and plan:
[wiki: /projects/cat-astrophe](https://wiki.teletypegames.org/hu/projects/cat-astrophe).
Version 1.0.0.

## Play

| Input | Action |
|---|---|
| Arrows | run (8 directions) |
| A (`Z`) | use catnip: every cat on screen freezes for 4 s in a rainbow trance, harmless |
| B (`X`) | use the spray bottle: every cat on screen flees backwards along its own path, harmless |

Cats come from every edge, flagged by a flashing hazard sign a moment before, and run at where the mouse
was when they appeared. One touch ends the run. Every cat that leaves the screen scores,
scared-off ones too. At most 6 cats are out at once.

| Stage (score) | Cat | Runs |
|---|---|---|
| 1 (0) | Chonk | straight at you |
| 2 (10) | Boing | two pounces: onto where you were, then out (harmless in the air, so run under it) |
| 3 (25) | Zoomies | in loops |
| 4 (45) | Sparky | zig-zag |
| 5 (70) | Lady Floofington | in waves |
| 6 (100) | Schrodinger | any of the above, picked when it appears |
| 7+ (every +30) | everyone | more often and faster, up to a cap |

Catnip (a grass tuft) and the spray bottle drift across now and then; touch one to pick it
up. You hold at most one of each, and a kind only shows up while you don't hold it. The
best score is saved on the cartridge; reach it and the score starts beating like a heart,
faster every stage. The title leads into a short how-to-play screen; after a game over, A
plays again straight away.

## Build

```sh
make build    # inc/ files in cat-astrophe.inc order -> cat-astrophe.lua
make run      # build + local tic80
make lint     # luacheck on the merged file, errors mapped back to inc/
lua tests/paths.lua && lua tests/stages.lua && lua tests/pickups.lua && lua tests/hud.lua
lua tests/smoke.lua   # headless runs of the built cart (make build first)
```

[ticlib](https://git.teletypegames.org/libs/ticlib) 1.0.0 is in `lib/ticlib` (a git subtree, never edited here): the scene loop of `core` (`go`, `tick`, `clamp`), the Teletype Games logo screens (`ttg`) and the headless TIC-80 stub of the tests (`lib/ticlib/test/tic_stub.lua`); the `.inc` lists its files relative to `inc/`.

The contract every module builds on is the header of `inc/core.lua`; the tuning knobs
(stage gates, spawn rates, speeds, the cat cap) are the constants below it. Sounds and
music live in `inc/meta/meta.assets.lua` (edit them in TIC-80, then `make export_assets`).

## Graphics

Every picture is an indexed `.aseprite` file in `assets_src/`, one per label (the mouse,
each cat, the pickups and their HUD icons, the floor tiles, the TTG logo). WarpEngine
Paint exports them into the cart's `-- <TILES>`, `-- <SPRITES>` and `-- <MAP>` rows of
`inc/meta/meta.assets.lua`: each source keeps its cart and place (`SPRITES:0:<first tile>`),
the logo is a background laid at map cell 30,0. Never edit those rows by hand: change the
source in the WarpEngine Toolbox's Paint, then *Export All Sprites* or
`warpengine-paint export`; `warpengine-paint check` (also run by CI) tells whether every
export is up to date.
