game = {}

--- Game: the play scene; owns the game state g.
--- @section game

do
local g
local BANNER_T = 90

--- Starts a fresh run.
--- @within game
function game.enter()
  g = {score = 0, best = core.best(), stage = 1, t = 0, mouse = player.new(),
    cats = {}, pickups = {}, held = {catnip = false, spray = false},
    gap = 60, banner = BANNER_T}
  game.g = g
  core.music(MUS_GAME)
end

--- One frame of play: input, mouse, cats, stage-ups; a touch freezes for DEAD_T, then "over".
--- @within game
function game.update()
  if g.dead then
    g.dead = g.dead - 1
    if g.dead <= 0 then core.go(scenes.over, {score = g.score, best = g.best}) end
    return
  end
  g.t = g.t + 1
  g.inp = core.input()
  player.update(g.mouse, g.inp)
  cats.update(g)
  local n = stages.of(g.score)
  if n > g.stage then
    g.stage, g.banner = n, BANNER_T
    core.sfx(SFX_STAGE)
  end
  if g.banner > 0 then g.banner = g.banner - 1 end
  if cats.hit(g) then
    g.dead = DEAD_T
    core.music()
    core.sfx(SFX_SQUEAK)
  end
end

local function floor()
  cls(7) -- teal kitchen lino
  for x = 0, W, 24 do line(x, 0, x, H, 6) end
  for y = 0, H, 24 do line(0, y, W, y, 6) end
end

--- Draws the floor, the cats, the mouse and the HUD.
--- @within game
function game.draw()
  floor()
  cats.draw(g)
  player.draw(g.mouse, g.dead ~= nil)
  hud.draw(g)
end
end
