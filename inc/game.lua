game = {}

--- Game: the play scene; owns the game state g.
--- @section game

do
local g
local BANNER_T, BURST_T = 90, 24
local RAINBOW = {2, 3, 4, 5, 11, 10, 9}
local TEMPO0, TEMPO_UP, TEMPO_MAX = 140, 6, 200 -- the game track speeds up per stage

local function music()
  core.music(MUS_GAME, math.min(TEMPO_MAX, TEMPO0 + TEMPO_UP * (g.stage - 1)))
end

--- Starts a fresh run.
--- @within game
function game.enter()
  g = {score = 0, best = core.best(), stage = 1, t = 0, mouse = player.new(),
    cats = {}, pickups = {}, held = {catnip = false, spray = false},
    gap = 60, banner = BANNER_T}
  pickups.reset(g)
  game.g = g
  music()
end

-- A / B: use what you hold
local function use()
  if g.inp.ap and g.held.catnip then
    g.held.catnip, g.burst = false, {kind = "catnip", t = BURST_T}
    cats.trance(g)
    core.sfx(SFX_TRANCE, 30)
  end
  if g.inp.bp and g.held.spray then
    g.held.spray, g.burst = false, {kind = "spray", t = BURST_T}
    cats.scare(g)
    core.sfx(SFX_SPRAY, 30)
  end
  if g.burst then
    g.burst.t = g.burst.t - 1
    if g.burst.t <= 0 then g.burst = nil end
  end
end

--- One frame of play: input, mouse, cats, stage-ups; a touch freezes for DEAD_T, then "over".
--- @within game
function game.update()
  if g.dead then
    g.dead = g.dead - 1
    if g.dead <= 0 then core.go(scenes.over, {score = g.score, best = g.best, stage = g.stage}) end
    return
  end
  g.t = g.t + 1
  g.inp = core.input()
  use()
  player.update(g.mouse, g.inp)
  cats.update(g)
  pickups.update(g)
  local n = stages.of(g.score)
  if n > g.stage then
    g.stage, g.banner = n, BANNER_T
    core.sfx(SFX_STAGE, 30, nil, 2)
    music()
  end
  if g.banner > 0 then g.banner = g.banner - 1 end
  if hud.thump(g) then core.sfx(SFX_THUMP, 20, nil, 2) end
  g.killer = cats.hit(g)
  if g.killer then
    g.dead = DEAD_T
    core.music()
    core.sfx(SFX_SQUEAK, 20)
  end
end

local function floor()
  cls(7) -- teal kitchen lino
  for x = 0, W, 24 do line(x, 0, x, H, 6) end
  for y = 0, H, 24 do line(0, y, W, y, 6) end
end

-- the use of an item: a ring out of the mouse (rainbow catnip wave, a spray of droplets)
local function burst()
  local b = g.burst
  if not b then return end
  local r, x, y = (BURST_T - b.t) * 12, math.floor(g.mouse.x), math.floor(g.mouse.y)
  if b.kind == "catnip" then
    for i = 0, 2 do circb(x, y, r - i * 3, RAINBOW[(b.t + i) % #RAINBOW + 1]) end
  else
    for a = 0, 15 do
      local ang = a * math.pi / 8 + b.t / 10
      circ(x + math.floor(r * math.cos(ang)), y + math.floor(r * math.sin(ang)), 1, a % 2 == 0 and 11 or 12)
    end
  end
end

--- Draws the floor, the pickups, the cats, the mouse, the item burst and the HUD.
--- @within game
function game.draw()
  floor()
  pickups.draw(g)
  cats.draw(g)
  player.draw(g.mouse, g.dead ~= nil)
  burst()
  if g.dead then -- the winner gloats
    local k = g.killer
    print("NOM!", math.floor(k.x) - 11, math.floor(k.y) - 18, 12, false, 1, false)
  end
  hud.draw(g)
end
end
