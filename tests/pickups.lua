-- pickups.lua: lua tests/pickups.lua (from the repo root)
-- Pickup spawning rules, catnip trance and spray scare-off on a bare game state.
local stub = dofile("lib/ticlib/test/tic_stub.lua")
stub.load("core.lua", "../lib/ticlib/core/core.lua", "paths.lua", "stages.lua", "player.lua", "cats.lua", "pickups.lua")

local function state()
  local g = {score = 0, stage = 1, mouse = player.new(), cats = {}, pickups = {}, prints = {},
    held = {catnip = false, spray = false}, gap = 1e9}
  pickups.reset(g)
  return g
end

local function count(g, kind)
  local n = 0
  for _, m in ipairs(g.pickups) do if m.kind == kind then n = n + 1 end end
  return n
end

math.randomseed(5)

-- the timers: first spawn inside [lo, hi]; never two of a kind out; none while held
local g = state()
g.mouse.x, g.mouse.y = -1000, -1000 -- never touches anything
local first = {}
for f = 1, SPRAY_GAP[2] * 3 do
  pickups.update(g)
  for _, k in ipairs({"catnip", "spray"}) do
    if not first[k] and count(g, k) > 0 then first[k] = f end
    assert(count(g, k) <= 1, "two " .. k .. " out at once")
  end
end
assert(first.catnip and first.catnip >= CATNIP_GAP[1] and first.catnip <= CATNIP_GAP[2], "catnip timer off: " .. tostring(first.catnip))
assert(first.spray and first.spray >= SPRAY_GAP[1] and first.spray <= SPRAY_GAP[2], "spray timer off: " .. tostring(first.spray))

g = state()
g.mouse.x, g.mouse.y = -1000, -1000
g.held.catnip = true
for _ = 1, CATNIP_GAP[2] * 3 do
  pickups.update(g)
  assert(count(g, "catnip") == 0, "catnip spawned while one is held")
end

-- a missed pickup crosses and is gone; a touched one is held
g = state()
g.mouse.x, g.mouse.y = -1000, -1000
pickups.spawn(g, "spray")
g.ptimer.spray = 1e9
for _ = 1, 2000 do pickups.update(g) end
assert(#g.pickups == 0, "a missed pickup never left")
assert(not g.held.spray, "a missed pickup was collected")

g = state()
pickups.spawn(g, "catnip")
local m = g.pickups[1]
g.mouse.x, g.mouse.y = paths.pos(m, m.s + PICK_V)
pickups.update(g)
assert(g.held.catnip and #g.pickups == 0, "touching a pickup did not collect it")

-- catnip: arrived running cats freeze and are harmless, warning ones are not touched
g = state()
cats.spawn(g)
cats.spawn(g)
local run, warn = g.cats[1], g.cats[2]
run.mode, run.s = "run", 60
paths.place(run)
cats.trance(g)
assert(run.mode == "trance" and warn.mode == "warn", "trance hit the wrong cats")
g.mouse.x, g.mouse.y = run.x, run.y
local s = run.s
for _ = 1, TRANCE_T - 1 do
  cats.update(g)
  assert(cats.hit(g) ~= run, "a tranced cat caught the mouse")
end
assert(run.s == s, "a tranced cat moved")
cats.update(g)
assert(run.mode == "run", "trance never ended")

-- spray: arrived cats (tranced too) flee back along their path, each scores on leaving
g = state()
for _ = 1, 3 do cats.spawn(g) end
local a, b, c = g.cats[1], g.cats[2], g.cats[3]
a.mode, a.s = "run", 80
b.mode, b.s = "trance", 30
b.t = TRANCE_T
paths.place(a)
paths.place(b)
cats.scare(g)
assert(a.mode == "flee" and b.mode == "flee" and c.mode == "warn", "spray hit the wrong cats")
g.mouse.x, g.mouse.y = a.x, a.y
assert(cats.hit(g) == nil, "a fleeing cat caught the mouse")
local before = a.s
cats.update(g)
assert(a.s < before, "a fleeing cat did not go back")
for _ = 1, 200 do cats.update(g) end
local left = {}
for _, m2 in ipairs(g.cats) do left[m2] = true end
assert(not left[a] and not left[b], "fleeing cats never left")
assert(g.score >= 2, "scared-off cats did not score")

-- Boing: harmless in the air, deadly crouching or landed
g = state()
g.stage = 2
local bo
repeat
  g.cats = {}
  cats.spawn(g)
  bo = g.cats[1]
until bo.kind == "boing"
bo.mode = "run"
bo.s = LEAP_CROUCH * bo.v + bo.l1 / LEAP_AIR / 2 -- top of the 1st leap
paths.place(bo)
g.mouse.x, g.mouse.y = bo.x, bo.y
assert(bo.z > 3 and cats.hit(g) == nil, "a cat in mid-air caught the mouse")
bo.s = LEAP_CROUCH * bo.v + bo.l1 / LEAP_AIR + 1 -- landed
paths.place(bo)
g.mouse.x, g.mouse.y = bo.x, bo.y
assert(cats.hit(g) == bo, "a landed cat did not catch the mouse")

stub.log("pickups ok")
