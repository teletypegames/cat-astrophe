scenes = {}

--- Scenes: title and game over (polish: step 4).
--- @section scenes

do
local QUIPS = {
  "You were a snack.", "Nom. Nom. Nom.", "The cat says thanks.",
  "Should have brought more cheese.", "Nine lives. You had one.",
}
local INPUT_T = 30 -- frames before a menu takes input (no mashed-through screens)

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

--- Title, best score, controls.
--- @within scenes
function scenes.title.draw()
  cls(8)
  hud.cprint("CAT-ASTROPHE", 24, 4, 2)
  hud.cprint("BEST " .. core.best(), 50, 12)
  hud.cprint("ARROWS run    A catnip    B spray", 80, 13)
  if (core.f // 30) % 2 == 0 then hud.cprint("press A", 104, 12) end
end

scenes.over = {}

--- Saves a new best and picks a quip.
--- @within scenes
--- @param args table {score=, best=<best before the run>}.<br/>
function scenes.over.enter(args)
  local o = scenes.over
  o.score, o.new_best, o.t = args.score, args.score > args.best, 0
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

--- Score, quip, NEW BEST.
--- @within scenes
function scenes.over.draw()
  local o = scenes.over
  cls(0)
  hud.cprint("GAME OVER", 20, 2, 2)
  hud.cprint(o.quip, 44, 13)
  hud.cprint("SCORE " .. o.score, 64, 12, 2)
  if o.new_best and (core.f // 15) % 2 == 0 then hud.cprint("NEW BEST!", 84, 4) end
  hud.cprint("A again    B title", 112, 14)
end
end
