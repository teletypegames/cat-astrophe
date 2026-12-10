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
  "Boing. Boing. Nom.",
}
local INPUT_T = 30 -- frames before a menu takes input (no mashed-through screens)

-- the title is a little scene: a dark room, a big cat's eyes in the dark following the
-- mouse as it tiptoes along the skirting board, cheese on its head, to its hole
local HOLE_X, FLOOR_Y = 200, 104
local EYES = {92, 148}
local EYE_Y = 50
local TIPTOE, HOME_T = 0.35, 90 -- mouse px per frame; frames it stays in the hole

local function wall()
  cls(8)
  for x = 8, W, 16 do line(x, 0, x, 99, 1) end -- wallpaper
  rect(0, 100, W, 4, 15) -- skirting board
  line(0, 100, W, 100, 13)
  room.floor(FLOOR_Y)
  circ(HOLE_X, 88, 10, 0) -- the mouse hole
  rect(HOLE_X - 10, 88, 21, 12, 0)
end

local function eyes(tx)
  local closed = core.f % 200 < 6
  for _, ex in ipairs(EYES) do
    if closed then
      line(ex - 16, EYE_Y, ex + 16, EYE_Y, 5)
    else
      elli(ex, EYE_Y, 16, 9, 5)
      ellib(ex, EYE_Y, 16, 9, 6)
      local dx = core.clamp(math.floor((tx - ex) / 12), -9, 9)
      elli(ex + dx, EYE_Y, 2, math.floor(8 * math.sqrt(1 - (dx / 16) ^ 2)), 0) -- slit pupil
      pix(ex + dx + 2, EYE_Y - 4, 12)
    end
  end
end

local function letters()
  local s = "CAT-ASTROPHE"
  local x = math.floor((W - print(s, 0, -99, 0, false, 2)) / 2)
  for i = 1, #s do
    local ch = s:sub(i, i)
    local y = 6 + math.floor(2 * math.sin(core.f / 7 + i * 0.7) + 0.5)
    local c = i <= 3 and 3 or ch == "-" and 2 or 12
    print(ch, x + 2, y + 2, 1, false, 2)
    print(ch, x, y, c, false, 2)
    x = x + print(ch, 0, -99, 0, false, 2)
  end
end

scenes.title = {}

--- Starts the title music and the mouse's walk.
--- @within scenes
function scenes.title.enter()
  local t = scenes.title
  t.t, t.x, t.home = 0, -16, 0
  core.music(MUS_TITLE)
end

--- Walks the mouse to its hole (a rest inside, then again from the left); A or B goes to the intro.
--- @within scenes
function scenes.title.update()
  local t = scenes.title
  t.t = t.t + 1
  if t.home > 0 then
    t.home = t.home - 1
    if t.home == 0 then t.x = -16 end
  else
    t.x = t.x + TIPTOE
    if t.x >= HOLE_X - 8 then t.home = HOME_T end
  end
  local inp = core.input()
  if t.t > INPUT_T and inp.ap then core.go(scenes.intro) end
  if t.t > INPUT_T and inp.bp then core.go(scenes.credits) end
end

--- The room, the eyes on the mouse, the title, the question, the best score, the mouse.
--- @within scenes
function scenes.title.draw()
  local t = scenes.title
  wall()
  eyes(t.home > 0 and HOLE_X or t.x + 8)
  letters()
  hud.cprint("steal the treat, or be the treat", 26, 13)
  local best = core.best()
  if best > 0 then hud.cprint("BEST " .. best, 68, 12) end
  if math.floor(core.f / 30) % 2 == 0 then hud.cprint("A: play   B: credits", 82, 4) end
  if t.home == 0 then spr(SPR_MOUSE + (math.floor(core.f / 10)) % 2 * 2, math.floor(t.x), 88, KEY, 1, 0, 0, 2, 2) end
end

-- how to play: one line each, with an icon
local HOWTO = {
  {"a cat is coming", function(x, y) hud.warn(x + 8, y + 3, core.f) end},
  {"run away from them", function(x, y) spr(SPR_CHONK + (math.floor(core.f / 10)) % 2 * 2, x, y - 5, KEY, 1, 0, 0, 2, 2) end},
  {"A catnip: cats trance out, harmless", function(x, y) spr(SPR_CATNIP_S, x + 4, y - 1, KEY) end},
  {"B spray: cats flee back, harmless", function(x, y) spr(SPR_SPRAY_S, x + 4, y - 1, KEY) end},
}

scenes.intro = {}

--- Shows how to play.
--- @within scenes
function scenes.intro.enter()
  scenes.intro.t = 0
end

--- A or B starts the run.
--- @within scenes
function scenes.intro.update()
  scenes.intro.t = scenes.intro.t + 1
  if scenes.intro.t > INPUT_T and core.input().any then core.go(game) end
end

--- The rules, one icon and one line each.
--- @within scenes
function scenes.intro.draw()
  cls(8)
  hud.cprint("HOW TO SURVIVE", 6, 4, 2)
  for i, h in ipairs(HOWTO) do
    local y = 34 + (i - 1) * 20
    h[2](8, y)
    print(h[1], 30, y, 12)
  end
  if scenes.intro.t > INPUT_T and (math.floor(core.f / 30)) % 2 == 0 then hud.cprint("press A to start", 124, 4) end
end

-- the TTG logo at boot, and the credits (title B)
local function any_button() return core.input().any end
scenes.splash = ttg.screen({wait = 150, skip = any_button, after = function() return scenes.title end})
scenes.credits = ttg.screen({text = "A Teletype Games", skip = any_button, after = function() return scenes.title end})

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
  spr(SPR_MOUSE_DEAD, math.floor(W / 2) - 8, 24, KEY, 1, 0, 0, 2, 2)
  hud.cprint(o.quip, 46, 13)
  hud.cprint("SCORE " .. o.score, 60, 12, 2)
  hud.cprint("stage " .. o.stage .. "   best " .. o.best, 78, 14)
  if o.new_best and (math.floor(core.f / 15)) % 2 == 0 then hud.cprint("NEW BEST!", 92, 4, 2) end
  if o.t > INPUT_T then hud.cprint("A again    B title", 120, 13) end
end
end
