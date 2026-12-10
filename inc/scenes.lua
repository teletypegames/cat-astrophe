scenes = {}

--- Scenes: title and game over.
--- @section scenes

do
local QUIPS = {
  "You were a snack.",
  "Nine lives. You had one.",
  "The cheese helmet did not help.",
  "Curiosity got the... mouse?",
  "Purr-haps next time.",
  "A truly cat-astrophic outcome.",
  "Chonk sends his regards.",
  "Schrodinger says: both. You lost both.",
  "Should have brought more catnip.",
  "Meow you know.",
}
local INPUT_T = 30 -- frames before a menu takes input (no mashed-through screens)

-- the mouse runs from the whole cast along the bottom of the title
local PARADE = {
  {SPR_MOUSE, 5}, {SPR_CHONK, 10}, {SPR_ZOOMIES, 5},
  {SPR_SPARKY, 6}, {SPR_FLOOF, 12}, {SPR_SCHROD, 8},
}

local function parade(y)
  local span = W + 40
  local head = (core.f * 0.8) % span
  for i, p in ipairs(PARADE) do
    local gap = i == 1 and 0 or 18 + (i - 1) * 22 -- a head start for the mouse
    local x = math.floor((head - gap) % span) - 20
    spr(p[1] + (core.f // p[2]) % 2 * 2, x, y, 0, 1, 0, 0, 2, 2)
  end
end

local function floor()
  cls(8)
  rect(0, 110, W, 26, 7)
  line(0, 110, W, 110, 6)
end

scenes.title = {}

--- Starts the title music.
--- @within scenes
function scenes.title.enter()
  scenes.title.t = 0
  core.music(MUS_TITLE)
end

--- A or B starts a run.
--- @within scenes
function scenes.title.update()
  scenes.title.t = scenes.title.t + 1
  if scenes.title.t > INPUT_T and core.input().any then core.go(game) end
end

--- Title, best score, controls, the chase.
--- @within scenes
function scenes.title.draw()
  floor()
  local bob = (core.f // 20) % 2
  hud.cprint("CAT-ASTROPHE", 12 + bob, 4, 2)
  hud.cprint("a mouse, a cheese hat, too many cats", 32, 13)
  local best = core.best()
  if best > 0 then hud.cprint("BEST " .. best, 46, 12) end
  spr(SPR_CATNIP_S, 54, 62, 0)
  print("A  catnip: cats trance out", 66, 63, 12)
  spr(SPR_SPRAY_S, 54, 74, 0)
  print("B  spray: cats run away", 66, 75, 12)
  if (core.f // 30) % 2 == 0 then hud.cprint("press A to run", 92, 4) end
  parade(112)
end

scenes.over = {}

--- Saves a new best and picks a quip.
--- @within scenes
--- @param args table {score=, best=<best before the run>, stage=}.<br/>
function scenes.over.enter(args)
  local o = scenes.over
  o.score, o.stage, o.t = args.score, args.stage, 0
  o.new_best = args.score > args.best
  o.best = math.max(args.score, args.best)
  o.quip = QUIPS[math.random(#QUIPS)]
  if o.new_best then core.set_best(args.score) end
end

--- A plays again, B goes back to the title.
--- @within scenes
function scenes.over.update()
  local o = scenes.over
  o.t = o.t + 1
  if o.t <= INPUT_T then return end
  local inp = core.input()
  if inp.ap then core.go(game) elseif inp.bp then core.go(scenes.title) end
end

--- Score, stage reached, quip, NEW BEST, the squashed mouse.
--- @within scenes
function scenes.over.draw()
  local o = scenes.over
  cls(0)
  hud.cprint("GAME OVER", 10, 2, 2)
  spr(SPR_MOUSE_DEAD, W // 2 - 8, 24, 0, 1, 0, 0, 2, 2)
  hud.cprint(o.quip, 46, 13)
  hud.cprint("SCORE " .. o.score, 60, 12, 2)
  hud.cprint("stage " .. o.stage .. "   best " .. o.best, 78, 14)
  if o.new_best and (core.f // 15) % 2 == 0 then hud.cprint("NEW BEST!", 92, 4, 2) end
  if o.t > INPUT_T then hud.cprint("A again    B title", 120, 13) end
end
end
