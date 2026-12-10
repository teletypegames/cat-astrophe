--- Cat-astrophe: a mouse dodges ever stranger cats that come in from every edge.
-- @module cat-astrophe

--- Core: constants, input, helpers and scene switching; the module contract below.
--- @section core

--
-- ===================================================================
-- CONTRACT (every module builds on this; change it only via the lead)
-- ===================================================================
-- Screen 240x136, 60 fps; every timer counts frames. The whole screen
-- is the field; the HUD (y 0..7: score, best, stage, item slots) is
-- drawn on top of it. Every x,y is a CENTRE (sprites drawn at x-8,y-8).
-- Things spawn MARGIN px outside the screen and are gone once out of
-- sight again: paths.off = more than OUT px outside (OUT < MARGIN, so a
-- path played back to its origin is off too).
-- Palette: Sweetie 16 (0 black 1 purple 2 red 3 orange 4 yellow
-- 5 lime 6 green 7 teal 8 navy 9 blue 10 sky 11 cyan 12 white
-- 13 light grey 14 grey 15 dark grey).
-- In-game text is English ASCII: the TIC-80 font has no accented letters.
--
-- Input: core.input() -> {dx=<-1|0|1>, dy=<-1|0|1> held (8-dir),
--   ap=<bool> A just pressed (catnip), bp=<bool> B just pressed (spray),
--   any=<bool> A or B just pressed (menus)}
--   The game scene calls it ONCE per frame and stores it in g.inp;
--   everyone else reads g.inp. Only core.lua calls btn/btnp.
--
-- Mover (a cat or a pickup; made by cats.spawn / pickups.spawn):
--   {kind=<CATS[i].name|"catnip"|"spray">,
--    pat="line"|"leap"|"circle"|"zigzag"|"wavy",
--    ox=,oy=   origin, MARGIN px outside an edge (s=0 is here)
--    dx=,dy=   unit direction of travel (cats: at the mouse when spawned)
--    s=0       px travelled along the path; position = paths.pos(m, m.s)
--    v=        px per frame (the stage's speed)
--    x=,y=     current centre on the floor, set by paths.place(m)
--    z=0       height above the floor (only "leap" leaves it), set by place
--    l1=,l2=   "leap" only: length of the 1st leap (onto where the mouse
--              was) and the 2nd (out past the far edge), set by paths.leaps
--    mode="warn"|"run"|"trance"|"flee"
--    t=        frames left in "warn" / "trance" / the "HSSS!" of "flee"
--    seen=false  true once it has been on screen}
--   "warn"   : not moving yet; an "!" shows on the edge (WARN_T frames)
--   "run"    : s += v; deadly to the mouse (cats only) while on the floor
--              (z < 3): a leaping cat can be run under
--   "trance" : catnip; s frozen for TRANCE_T, harmless, then "run" again
--   "flee"   : spray; s -= FLEE_MUL*v (the path played backwards), harmless
--   A cat has ARRIVED once it is past "warn"; catnip and spray act on the
--   arrived ones only (the warning ones are not here yet).
--   Leaving: seen and paths.off(m), a fleeing cat back at s=0, or
--   s > paths.MAX_S (never came on screen). A cat that leaves scores +1,
--   whatever its mode.
--   A pickup that leaves is gone; touching one stores it (g.held).
--   A module may add private fields to m that only it reads.
--
-- Path shape (pure, paths.pos): along the travel direction and to its
-- side (perp = (-dy, dx)):
--   line   along=s                       side=0
--   leap   crouch LEAP_CROUCH frames, leap l1 (LEAP_AIR x faster, z an
--          arc), crouch, leap l2, then plain line; along/z are piecewise
--          in s
--   circle along=s + R*sin(s/k)          side=R*(1-cos(s/k))  (loops)
--   zigzag along=s                       side=triangle wave of s
--   wavy   along=s                       side=A*sin(s/k)
--   so flee (s going back) retraces every shape exactly.
--
-- Cats (CATS, by the stage that brings them; pat=nil: picked at spawn
-- from the other five):
--   1 chonk   line    fat orange tabby          "NOM?"
--   2 boing   leap    calico, crouch-wiggle     pounces where you were
--   3 zoomies circle  black, spiral eyes        3 a.m. energy
--   4 sparky  zigzag  Siamese, lightning tail   too much coffee
--   5 floof   wavy    grey Persian, surfs       Lady Floofington
--   6 schrod  random  cat in a box, flickers    Schrodinger
--
-- Stages: STAGE_AT = score gates of stages 1..6; past the last one a new
-- stage every OVERTIME points. stages.of(score) -> n.
-- stages.params(n) -> {gap=<frames between cat spawns>,
--   kinds={{cat=<CATS entry>, w=<spawn weight>, v=<px/frame>}, ...}}
--   Every stage unlocks its cat and speeds up / spawns more of the older
--   ones; overtime only scales, capped (GAP_MIN, V_MAX). Cat i at stage
--   n (n >= i) spawns at RATE0*(1+RATE_UP*(n-i)) per frame and runs at
--   V0*(1+V_UP*(n-i)); gap = 1 / the sum of the rates, w = the rate.
--   At most MAX_CATS cats at once (warning ones count): a due spawn
--   waits for a free place.
--
-- Pickups: catnip (CATNIP_GAP) and spray (SPRAY_GAP), random frames in
-- [lo,hi]. A type's timer runs only while that type is neither held nor
-- on screen. A pickup crosses as a "line" mover at a random angle (not
-- aimed: through a random point of the middle) at PICK_V. Max one held
-- per type: g.held.catnip / g.held.spray. g.ptimer = {catnip=, spray=}
-- frames to the next one, owned by pickups (pickups.reset(g) at start).
-- A uses catnip: every arrived running cat -> "trance" (TRANCE_T); new
-- spawns are unaffected. B uses spray: every arrived cat (tranced too)
-- -> "flee". The game draws the use as an expanding ring (g.burst).
--
-- Module APIs (each module is one global table):
--   paths.pos(m, s) -> x, y, z   pure
--   paths.place(m)               m.x, m.y = paths.pos(m, m.s); sets m.seen
--   paths.edge()  -> x, y        random point MARGIN px outside an edge
--   paths.aim(m, tx, ty)         m.dx, m.dy = unit vector from origin
--   paths.leaps(m, tx, ty)       m.l1, m.l2 for "leap" (after aim): land
--                                on tx,ty, then out past the far edge
--   paths.off(m)  -> bool        more than OUT px outside the screen
--   paths.MAX_S                  give-up distance
--   stages.of(score) -> n, stages.params(n) -> see above
--   cats.spawn(g)                one cat now (cats.update calls it)
--   (the mouse module is `player`: `mouse` is TIC-80's own mouse() API)
--   player.new() -> mo           {x=, y=, face=1|-1, moving=<bool>}
--   player.update(mo, inp)       move MOUSE_V px/frame, clamp to screen
--   player.draw(mo, dead)
--   cats.update(g)               spawn by g.stage, move, retire (+score)
--   cats.draw(g)
--   cats.trance(g), cats.scare(g)   catnip / spray on every arrived cat
--   cats.hit(g) -> cat|nil       a "run" cat touching the mouse (HIT_CAT)
--   pickups.reset(g)             fresh timers in g.ptimer
--   pickups.spawn(g, kind)       one pickup now (pickups.update calls it)
--   pickups.update(g)            timers, spawn, move, touch -> g.held
--   pickups.draw(g)
--   room.floor(top, shimmer)     the tiled floor (map) from screen y top
--   room.draw(g)                 floor, props, paw prints (g.prints, made
--                                by cats: one every 16 frames per walking
--                                cat, max 48); the hatching shimmers
--                                while any cat is tranced
--   core.pal(fn|nil)             palette map for the next draws: colour
--                                c draws as fn(c); nil = back to normal
--   hud.draw(g)                  score (heartbeat once g.score >= g.best
--                                and g.best > 0), best, stage, item slots,
--                                stage-up banner
--   hud.thump(g) -> bool         call once per played frame (advances the
--                                beat; true on the frame a lub lands). The
--                                heartbeat is silent: only the score pulses
--                                (white, big lub, bold dub) and the screen
--                                edge throbs red. It quickens per stage.
--   hud.warn(x, y, t)            the spawn warning: a flashing hazard sign
--                                centred at x,y (t = frames left)
--   hud.cprint(s, y, c, scale)   centred print
--   game  (itself a scene)
--   scenes.splash / scenes.title / scenes.intro / scenes.credits / scenes.over
--   ttg.logo(x, y), ttg.screen{text=, wait=, skip=, after=}   the TTG logo
--                                (background tiles 16..236, map RAM from
--                                30,0) and logo screens (inc/ttg.lua, the
--                                same file in every TTG TIC-80 game)
--   Scene = {enter=fn(args)|nil, update=fn(), draw=fn()}; core.go(scene, args)
--
-- Game state g (owned by game, read by everyone above):
--   {score=0, best=core.best(), stage=1, t=<frames played>, inp=,
--    mouse=, cats={}, pickups={}, prints={}, held={catnip=false, spray=false},
--    gap=<frames to next cat>, banner=<frames left of "STAGE n!">,
--    dead=<nil, or frames left of the death freeze before "over">,
--    ptimer=, burst=<nil or {kind="catnip"|"spray", t=<frames left>}>,
--    killer=<the cat that caught the mouse>, beat=, beat_p= (owned by hud)}
--   game.g is the current g (tests read it).
-- Scene flow: splash (TTG logo, ~2.5 s, a button skips) -> title;
--   title -A-> intro (how to play) -> game -> over {score=, best=<before
--   the run>, stage=} -> game (A, no intro) or title (B);
--   title -B-> credits -> title. over saves a new best via core.set_best.
--
-- Lua 5.1 syntax only: the release pipeline minifies with a Lua 5.1 parser,
-- so no // (math.floor(a / b) instead), no bitwise operators, no goto.
-- The build concatenates every file into ONE chunk: a module's private
-- locals live in a `do ... end` block after its global table line (no
-- leaks between files, Lua's 200-local limit per function).
--
-- Sound: SFX_* / MUS_* below; play through core.sfx / core.music.
-- Channels: music 0..1, jingles 2, everything else 3 (so a jingle never
-- cuts a meow). MUS_GAME restarts a notch faster at every
-- stage-up (under the jingle); the music stops when the mouse is caught. Each cat meows on SFX_MEOW at its own
-- CATS[i].note.
-- Assets (meta.assets.lua) build LAST: TIC-80 ends the code at the first
-- line starting with "-- <", so no other line may start that way.
-- Drawing: spr(SPR_*) with colour key KEY (7, teal: no sprite uses it),
-- so black (0) can outline the cats and the consumables; a palette map
-- (core.pal) must leave KEY alone. spr where a sprite exists,
-- primitives for the rest; each thing in one small local function.
-- ===================================================================

W, H = 240, 136
KEY = 7 -- sprites' transparent colour
U, D, L, R, A, B = 0, 1, 2, 3, 4, 5
MARGIN, OUT = 12, 9 -- OUT: a 16x16 sprite centre 9 px out is fully hidden
WARN_T, TRANCE_T, FLEE_MUL, DEAD_T = 24, 240, 2.5, 60
LEAP_CROUCH, LEAP_AIR = 30, 2.5 -- frames crouched before each leap; air speed multiplier
MOUSE_V, PICK_V = 1.5, 0.8
HIT_CAT, HIT_PICK = 9, 11 -- centre distance that counts as a touch

-- ponytail: start values, tuned by playing (plan: deferred to the play-test)
STAGE_AT = {0, 10, 25, 45, 70, 100}
OVERTIME = 30
RATE0, RATE_UP = 1 / 90, 0.3 -- stage 1: a chonk every 1.5 s; +30%/stage
V0, V_UP = 1.0, 0.1
GAP_MIN, V_MAX = 24, 2.6
MAX_CATS = 6
CATNIP_GAP, SPRAY_GAP = {600, 1200}, {900, 1800}

CATS = {
  {name = "chonk", pat = "line", note = "E-5"},
  {name = "boing", pat = "leap", note = "G-5"},
  {name = "zoomies", pat = "circle", note = "C-6"},
  {name = "sparky", pat = "zigzag", note = "E-6"},
  {name = "floof", pat = "wavy", note = "A-5"},
  {name = "schrod", pat = nil, note = "D-6"},
}

SFX_MEOW, SFX_PICK, SFX_TRANCE, SFX_SPRAY, SFX_SQUEAK, SFX_STAGE = 0, 1, 2, 3, 5, 6
MUS_TITLE, MUS_GAME = 0, 1

-- sprite sheet (ids 256+): 16x16 = 2x2 cells, 8x8 = 1 cell; +2 = 2nd frame
-- cats face right (drawn flipped when running left)
SPR_MOUSE, SPR_CHONK, SPR_ZOOMIES, SPR_SPARKY = 256, 260, 264, 268 -- 16x16 x2 (mouse: upright, cheese overhead)
SPR_FLOOF, SPR_SCHROD = 288, 292 -- 16x16 x2
SPR_SCHROD_EMPTY = 300 -- 16x16: the box with nobody in it (the flicker)
SPR_BOING = 326 -- 16x16: +0 crouching, +2 leaping
-- the four-legged mouse (until 2026-12-10) stays in the sheet: to bring it back, set
-- SPR_MOUSE, SPR_MOUSE_DEAD = SPR_MOUSE_CLASSIC, SPR_MOUSE_DEAD_CLASSIC
SPR_MOUSE_CLASSIC, SPR_MOUSE_DEAD_CLASSIC = 330, 334 -- 16x16 (+2 = 2nd run frame)
SPR_MOUSE_DEAD = 302 -- 16x16: squashed, the cheese knocked off
SPR_CATNIP, SPR_SPRAY = 296, 298 -- 16x16: a grass tuft, a spray bottle
SPR_BANG, SPR_SPARK, SPR_DROP = 320, 321, 322 -- 8x8
SPR_CATNIP_S, SPR_SPRAY_S = 323, 324 -- 8x8 HUD item icons
TILE_FLOOR, TILE_HATCH = 1, 2 -- 8x8 background tiles: plain and hatched linoleum

core = {f = 0}

do -- privates scoped: the cart is one chunk (200-local limit, no leaks)

--- Reads the gamepad for this frame (8-dir hold, A/B just pressed).
--- @within core
--- @return table Input table with dx, dy, ap, bp and any.
function core.input()
  local ap, bp = btnp(A), btnp(B)
  return {
    dx = (btn(R) and 1 or 0) - (btn(L) and 1 or 0),
    dy = (btn(D) and 1 or 0) - (btn(U) and 1 or 0),
    ap = ap, bp = bp, any = ap or bp,
  }
end

--- Clamps a value to a range.
--- @within core
--- @param v number The value.<br/>
--- @param lo number Lower bound.<br/>
--- @param hi number Upper bound.<br/>
--- @return number v limited to lo..hi.
function core.clamp(v, lo, hi)
  return math.max(lo, math.min(hi, v))
end

--- Tests whether two centres are closer than r.
--- @within core
--- @param a table Anything with x, y.<br/>
--- @param b table Anything with x, y.<br/>
--- @param r number Touch distance.<br/>
--- @return boolean True when they touch.
function core.near(a, b, r)
  local dx, dy = a.x - b.x, a.y - b.y
  return dx * dx + dy * dy < r * r
end

--- Sets the palette map (RAM 0x3FF0, one nibble per colour) for the draws that follow.
--- @within core
--- @param[opt] fn function Colour c draws as fn(c); nil maps every colour to itself.<br/>
function core.pal(fn)
  for c = 0, 15 do poke4(0x3FF0 * 2 + c, fn and fn(c) or c) end
end

--- The saved best score (pmem slot 0).
--- @within core
--- @return number The best score so far, 0 on a fresh cart.
function core.best()
  return pmem(0)
end

--- Saves a new best score (pmem slot 0).
--- @within core
--- @param n number The score.<br/>
function core.set_best(n)
  pmem(0, n)
end

--- Plays a sound effect (channel 3 unless told otherwise).
--- @within core
--- @param id number SFX id (one of the SFX_* constants).<br/>
--- @param[opt] dur number Duration in frames (default 30).<br/>
--- @param[opt] note string Note like "C-4"; nil plays the sfx's own note.<br/>
--- @param[opt] ch number Channel (default 3; 2 for the heartbeat and jingles).<br/>
function core.sfx(id, dur, note, ch)
  sfx(id, note, dur or 30, ch or 3)
end

--- Starts a music track, or stops the music when id is nil.
--- @within core
--- @param[opt] id number Track id (one of the MUS_* constants); nil stops the music.<br/>
--- @param[opt] tempo number Tempo override (the game track speeds up per stage).<br/>
function core.music(id, tempo)
  if id then music(id, -1, -1, true, false, tempo or -1) else music() end
end

--- Switches to a scene and calls its enter function, if any.
--- @within core
--- @param scene table The scene table (enter, update, draw).<br/>
--- @param[opt] args table Arguments for the scene's enter (default empty table).<br/>
function core.go(scene, args)
  core.scene = scene
  if scene.enter then scene.enter(args or {}) end
end

--- Advances the frame counter and runs the current scene's update and draw.
--- @within core
function core.tick()
  core.f = core.f + 1
  core.scene.update()
  core.scene.draw()
end
end
