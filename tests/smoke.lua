-- smoke.lua: plays whole runs headless on the built cart (make build first).
--   lua tests/smoke.lua [cat-astrophe.lua]
-- Fails on any runtime error, a run that never ends, or a stage that never comes.
local stub = dofile("lib/ticlib/test/tic_stub.lua")
local cart = arg[1] or "cat-astrophe.lua"
local fh = assert(io.open(cart))
-- without a PALETTE section TIC-80 loads an all-black palette: a silent black screen
local src = fh:read("a")
fh:close()
assert(src:find("\n%-%- <PALETTE>"), "cart has no PALETTE section")
-- CI minifies with a Lua 5.1 parser: Lua 5.3's integer division breaks the release build
for n, line in (src .. "\n"):gmatch("()([^\n]*)\n") do
  local code = line:match("^(.-)%-%-") or line
  assert(not code:find("//", 1, true), "Lua 5.3 // in the cart (use math.floor(a / b)): " .. line)
end
dofile(cart)

local function frame(held)
  stub.held = held or {}
  TIC()
  stub.step()
end

local function press(id)
  frame({[id] = true})
  frame()
end

local function wait(n) for _ = 1, n do frame() end end

local function mash()
  local h = {}
  if math.random() < 0.8 then h[math.random(U, R)] = true end
  if math.random() < 0.4 then h[math.random(U, R)] = true end
  if math.random() < 0.1 then h[math.random(A, B)] = true end
  return h
end

-- plays one run with random running; returns the final score
local function run()
  assert(core.scene == game, "not in the game")
  local held = mash()
  for _ = 1, 60 * 60 * 10 do
    if core.scene ~= game then break end
    if core.f % 20 == 0 then held = mash() end
    frame(held)
  end
  assert(core.scene == scenes.over, "run never ended")
  return scenes.over.score
end

-- title -> intro -> game
local function start()
  assert(core.scene == scenes.title, "not on the title")
  wait(30)
  press(A)
  assert(core.scene == scenes.intro, "A on the title did not open the intro")
  wait(30)
  press(A)
  assert(core.scene == game, "A on the intro did not start the game")
end

math.randomseed(7)
wait(10)
assert(core.scene == scenes.splash, "did not boot into the TTG splash")
wait(150)
assert(core.scene == scenes.title, "the splash did not give way to the title")
-- credits and back
wait(30)
press(B)
assert(core.scene == scenes.credits, "B on the title did not open the credits")
wait(30)
press(A)
assert(core.scene == scenes.title, "the credits did not go back to the title")
start()
local best = 0
for i = 1, 6 do
  local score = run()
  assert(scenes.over.new_best == (score > best), "new best flag wrong")
  best = math.max(best, score)
  assert(core.best() == best, "best not saved")
  assert(scenes.over.stage == stages.of(score), "game over shows the wrong stage")
  wait(30)
  press(i < 6 and A or B)
end
assert(core.scene == scenes.title, "B did not go back to the title")
assert(best > 0, "nobody ever scored")

-- an untouchable mouse: cats cross, scores climb, every stage and kind shows up
local hit = cats.hit
cats.hit = function() end
local thumps, thump = 0, hud.thump
hud.thump = function(g) local lub = thump(g) if lub then thumps = thumps + 1 end return lub end
start()
local kinds, most, seen = {}, 0, {}
for f = 1, 60 * 60 * 6 do
  if f % 600 == 300 then game.g.held.catnip = true; press(A) end
  if f % 600 == 0 then game.g.held.spray = true; press(B) end
  frame()
  most = math.max(most, #game.g.cats)
  for _, m in ipairs(game.g.cats) do seen[m.mode] = true end
  for _, m in ipairs(game.g.cats) do kinds[m.kind] = true end
end
local g = game.g
assert(g.stage >= 6, "stage " .. g.stage .. " after 6 min (score " .. g.score .. ")")
for _, c in ipairs(CATS) do assert(kinds[c.name], c.name .. " never spawned") end
assert(thumps > 10, "no heartbeat after passing the best (" .. thumps .. " thumps)")
hud.thump = thump
assert(seen.trance and seen.flee, "no trance or no flee in the untouchable run")
assert(most == MAX_CATS, "most cats at once: " .. most .. ", want the cap " .. MAX_CATS)
cats.hit = hit

stub.log(string.format("smoke ok: best run %d, untouchable run score %d stage %d, %d frames",
  best, g.score, g.stage, core.f))
