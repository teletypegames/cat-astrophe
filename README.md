# ticlib

The Lua frame that the Teletype Games TIC-80 games share: the `core` table with its scene loop,
the headless TIC-80 stub their tests run on, and the Teletype Games logo screens.

By Teletype Games and Mr.Two, the author of the games it came from (Cat-astrophe, Hiccup Hex).

A common library of Teletype Games, for TTG's own projects. It may hold TTG-specific
parts (the TTG splash, the house look, TTG services); the WarpEngine platform templates,
the Toolbox and the engine never refer to it.

Issues: [Common Libs](https://pm.teletypegames.org/projects/common-libs) (category ticlib).
Wiki: <https://wiki.teletypegames.org/development/common-libs/ticlib>.

## Using it in a project

```sh
ttg-lib add ticlib vX.Y.Z      # git subtree into lib/ticlib/ (SOURCE/lib/ticlib/ in a DOS program)
ttg-lib update ticlib vX.Y.Z
ttg-lib status
```

`ttg-lib` comes with the ttg Claude Code plugin (tools/ttg-marketplace). Never edit
`lib/ticlib/` in the project: what a project needs differently becomes a switch, a hook or
a replaceable part here, a new tag, then `ttg-lib update`.

### Wiring

A TIC-80 cart is one Lua chunk: the game's Makefile and the WarpEngine pipeline concatenate
the files its `<name>.inc` lists, each relative to `inc/`. The game lists the lib's files there
itself, so the pipeline builds it as before:

```
meta/meta.header.lua
core.lua
../lib/ticlib/core/core.lua
...
../lib/ticlib/ttg/ttg.lua
scenes.lua
main.lua
meta/meta.assets.lua
```

Only what is listed goes into the cart (the code size of a cart is limited). The Makefile adds
the dependency: `include lib/ticlib/ticlib.mk`, then `$(TICLIB_SRCS)` next to the game's
sources. The tests load the stub from the lib: `dofile("lib/ticlib/test/tic_stub.lua")`.

## Layout

| Folder | What |
|---|---|
| `core/` | the general code |
| `ttg/` | the TTG-specific part; it may use `core/`, `core/` never refers to it (`tools/check-core-ttg.sh`, run by CI) |

TTG-specific symbols carry the `ttg_` / `TTG_` / `Ttg` prefix.

## Contract

There is no `require`: each file adds global tables, and a later file may use what an earlier
one made. The game's own globals must not take these names.

| File | Gives | The game gives |
|---|---|---|
| `core/core.lua` | `core.f` (the frame count), `core.clamp`, `core.go(scene, args)`, `core.tick()`; it adds them to the game's `core` table (listed after the game's `core.lua`, which may make the table with its own fields) or makes it | its scenes: `{enter = fn(args) or nil, update = fn(), draw = fn()}`; `TIC()` calls `core.go` once, then `core.tick()` every frame |
| `ttg/ttg.lua` | `ttg.logo(x, y)`, `ttg.screen{text, wait, skip, after}` (a scene: black, the logo centred under an optional line; a button skips after 20 frames, `wait` moves on by itself) | `W`, `H`, and the logo, a WarpEngine Paint export of its `assets_src/ttg_logo.aseprite`: 17x13 cells of its map at `ttg.MX`, `ttg.MY` (30, 0 unless the game sets them), or 17x13 tiles from `ttg.TILE0` (set by the game), laid into the map RAM there on the first draw |
| `test/tic_stub.lua` | the TIC-80 API for plain Lua: drawing and sound calls recorded in `stub.calls`, `btn` / `btnp` from `stub.held` (`stub.step()` ends a frame), `pmem` in `stub.pmem`, `print` returning the width, `stub.load(...)` (files from `inc/`), `stub.log` (Lua's own print) | – |

`make check` runs the self-test (`test/run.lua`) and luacheck; CI runs the same.

## Releases

Semver tags `vX.Y.Z`, the same as `VERSION`, only on a green pipeline.

## License

MIT, see [LICENSE](LICENSE).
