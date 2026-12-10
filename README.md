# Cat-astrophe

A mouse in a cheese-wedge helmet dodges ever stranger cats that come in from every edge.
Every cat that leaves the screen is a point. Every few points a new kind of cat joins in,
and the old ones get faster. Catnip sends them into a psychedelic trance; the spray bottle
sends them back the way they came. One touch and you're a snack.

TIC-80 (Lua), 1 player. Work in progress (0.1.0).

## Play

| Input | Action |
|---|---|
| Arrows | run (8 directions) |
| A (`Z`) | use catnip: every cat on screen freezes for 4 s, harmless |
| B (`X`) | use the spray bottle: every cat on screen flees backwards along its path |

| Stage (score) | Cat | Runs |
|---|---|---|
| 1 (0) | Chonk | straight at you |
| 2 (10) | Zoomies | in loops |
| 3 (25) | Sparky | zig-zag |
| 4 (45) | Lady Floofington | in waves |
| 5 (70) | Schrodinger | any of the above, you'll see |
| 6+ (every +30) | everyone | faster |

You hold at most one catnip and one spray. The best score is saved; reach it and the
counter starts beating like your heart.

## Build

```sh
make build    # inc/ files in cat-astrophe.inc order -> cat-astrophe.lua
make run      # build + local tic80
make lint     # luacheck on the merged file, errors mapped back to inc/
lua tests/smoke.lua   # headless run of the built cart
```

The contract every module builds on is the header of `inc/core.lua`.
