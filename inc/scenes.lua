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

-- the title is a little scene: a dark room, a big cat's eyes in the dark, one cat on
-- patrol along the floor, and the mouse peeking out of its hole (ducking when the cat is close)
local PATROL = { -- sprite, frames per step, px per frame, hops
  {SPR_CHONK, 10, 0.5}, {SPR_BOING, 0, 0.9, true}, {SPR_ZOOMIES, 5, 1.4},
  {SPR_SPARKY, 6, 1.0}, {SPR_FLOOF, 12, 0.4}, {SPR_SCHROD, 8, 0.7},
}
local HOLE_X, FLOOR_Y = 200, 104
local EYES = {92, 148}
local EYE_Y = 50

local function wall()
  cls(8)
  for x = 8, W, 16 do line(x, 0, x, 99, 1) end -- wallpaper
  rect(0, 100, W, 4, 15) -- skirting board
  line(0, 100, W, 100, 13)
  room.floor(FLOOR_Y)
end

local function eyes(tx)
  local closed = core.f % 200 < 6
  for _, ex in ipairs(EYES) do
    if closed then
      line(ex - 16, EYE_Y, ex + 16, EYE_Y, 5)
    else
      elli(ex, EYE_Y, 16, 9, 5)
      ellib(ex, EYE_Y, 16, 9, 6)
      local dx = core.clamp((tx - ex) // 12, -9, 9)
      elli(ex + dx, EYE_Y, 2, math.floor(8 * math.sqrt(1 - (dx / 16) ^ 2)), 0) -- slit pupil
      pix(ex + dx + 2, EYE_Y - 4, 12)
    end
  end
end

local function letters()
  local s = "CAT-ASTROPHE"
  local x = (W - print(s, 0, -99, 0, false, 2)) // 2
  for i = 1, #s do
    local ch = s:sub(i, i)
    local y = 6 + math.floor(2 * math.sin(core.f / 7 + i * 0.7) + 0.5)
    local c = i <= 3 and 3 or ch == "-" and 2 or 12
    print(ch, x + 2, y + 2, 1, false, 2)
    print(ch, x, y, c, false, 2)
    x = x + print(ch, 0, -99, 0, false, 2)
  end
end

local function hole(near)
  circ(HOLE_X, 88, 10, 0)
  rect(HOLE_X - 10, 88, 21, 12, 0)
  if near then -- hiding: just the eyes, and a squeak of alarm
    local shut = core.f % 50 < 4
    if not shut then
      pix(HOLE_X - 3, 92, 12)
      pix(HOLE_X + 1, 92, 12)
    end
    print("!", HOLE_X - 1, 68, 2)
  else
    spr(SPR_MOUSE + (core.f // 40) % 2 * 2, HOLE_X - 9, 84, 0, 1, 1, 0, 2, 2)
  end
end

scenes.title = {}

--- Starts the title music and the patrol.
--- @within scenes
function scenes.title.enter()
  local t = scenes.title
  t.t, t.cat, t.x, t.dir = 0, 1, -20, 1
  core.music(MUS_TITLE)
end

--- Moves the patrolling cat (a new one each pass, turning at the ends); A or B starts a run.
--- @within scenes
function scenes.title.update()
  local t = scenes.title
  t.t = t.t + 1
  t.x = t.x + t.dir * PATROL[t.cat][3]
  if t.x > W + 20 or t.x < -36 then
    t.dir, t.cat = -t.dir, t.cat % #PATROL + 1
  end
  if t.t > INPUT_T and core.input().any then core.go(game) end
end

--- The room, the eyes, the title, the controls, the patrol and the mouse in its hole.
--- @within scenes
function scenes.title.draw()
  local t = scenes.title
  local p = PATROL[t.cat]
  wall()
  eyes(t.x + 8)
  letters()
  hud.cprint("a mouse, a cheese hat, too many cats", 24, 13)
  local best = core.best()
  if best > 0 then hud.cprint("BEST " .. best, 64, 12) end
  spr(SPR_CATNIP_S, 62, 74, 0)
  print("A catnip", 72, 75, 12)
  spr(SPR_SPRAY_S, 122, 74, 0)
  print("B spray", 132, 75, 12)
  if (core.f // 30) % 2 == 0 then hud.cprint("press A to run", 88, 4) end
  hole(math.abs(t.x + 8 - HOLE_X) < 50)
  local id, y = p[1], FLOOR_Y + 4
  if p[4] then -- Boing bounds along: leap frame in the air, crouch frame on the floor
    local z = math.floor(10 * math.abs(math.sin(core.f / 14)))
    if z > 1 then id, y = id + 2, y - z end
  else
    id = id + (core.f // p[2]) % 2 * 2
  end
  spr(id, math.floor(t.x), y, 0, 1, t.dir < 0 and 1 or 0, 0, 2, 2)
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
