-- hud.lua: lua tests/hud.lua (from the repo root)
-- The heartbeat: when it starts, how often it lands, that it quickens with the stage.
local stub = dofile("lib/ticlib/test/tic_stub.lua")
stub.load("core.lua", "../lib/ticlib/core/core.lua", "hud.lua")

local function beats(g, frames)
  local at = {}
  for f = 1, frames do
    if hud.thump(g) then at[#at + 1] = f end
  end
  return at
end

-- no best yet (first run ever): never beats, whatever the score
local g = {score = 50, best = 0, stage = 1}
assert(#beats(g, 300) == 0, "beats without a best score")

-- below the best: silent
g = {score = 9, best = 10, stage = 1}
assert(#beats(g, 300) == 0, "beats below the best")

-- the tie starts it on that very frame, then steady
g.score = 10
local at = beats(g, 200)
assert(at[1] == 1, "the tie does not beat at once")
local p1 = at[2] - at[1]
for i = 3, #at do assert(at[i] - at[i - 1] == p1, "uneven beat") end

-- a later stage beats faster, but not faster than the floor
g = {score = 99, best = 10, stage = 6}
at = beats(g, 200)
assert(at[2] - at[1] < p1, "stage 6 does not beat faster than stage 1")
g = {score = 999, best = 10, stage = 40}
at = beats(g, 200)
local fastest = at[2] - at[1]
g.stage = 80
at = beats(g, 200)
assert(at[2] - at[1] == fastest and fastest >= 20, "no floor on the beat: " .. fastest)

-- falling below (cannot happen in play, but the state must reset)
g = {score = 10, best = 10, stage = 1}
beats(g, 5)
g.score = 9
assert(#beats(g, 100) == 0 and g.beat == nil, "keeps beating below the best")

stub.log("hud ok")
