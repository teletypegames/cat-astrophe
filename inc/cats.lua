cats = {}

--- Cats: spawning, the five cat types, trance and flee.
--- @section cats

do
local PATS = {"line", "circle", "zigzag", "wavy"} -- Schrodinger picks one at spawn

local function pick(kinds)
  local total = 0
  for _, k in ipairs(kinds) do total = total + k.w end
  local r = math.random() * total
  for _, k in ipairs(kinds) do
    r = r - k.w
    if r <= 0 then return k end
  end
  return kinds[#kinds]
end

--- Spawns one cat for the current stage, aimed at where the mouse is now.
--- @within cats
--- @param g table The game state.<br/>
function cats.spawn(g)
  local k = pick(stages.params(g.stage).kinds)
  local m = {kind = k.cat.name, pat = k.cat.pat or PATS[math.random(#PATS)],
    s = 0, v = k.v, mode = "warn", t = WARN_T, seen = false}
  m.ox, m.oy = paths.edge()
  paths.aim(m, g.mouse.x, g.mouse.y)
  paths.place(m)
  g.cats[#g.cats + 1] = m
  core.sfx(SFX_MEOW, 20, k.cat.note)
end

--- Spawns on the stage's clock, moves every cat by its mode, retires the gone ones (+1 score each).
--- @within cats
--- @param g table The game state.<br/>
function cats.update(g)
  g.gap = g.gap - 1
  if g.gap <= 0 then
    cats.spawn(g)
    g.gap = stages.params(g.stage).gap
  end
  for i = #g.cats, 1, -1 do
    local m = g.cats[i]
    if m.mode == "warn" or m.mode == "trance" then
      m.t = m.t - 1
      if m.t <= 0 then m.mode = "run" end
    elseif m.mode == "run" then
      m.s = m.s + m.v
    elseif m.mode == "flee" then
      m.s = math.max(0, m.s - FLEE_MUL * m.v)
    end
    paths.place(m)
    if (m.seen and paths.off(m)) or m.s > paths.MAX_S then
      table.remove(g.cats, i)
      g.score = g.score + 1
    end
  end
end

--- The first running cat touching the mouse, if any.
--- @within cats
--- @param g table The game state.<br/>
--- @return table|nil The cat.
function cats.hit(g)
  for _, m in ipairs(g.cats) do
    if m.mode == "run" and core.near(m, g.mouse, HIT_CAT) then return m end
  end
end

-- drawing: primitives until the sprites land (step 5); x,y centre, f facing
local function ears(x, y, c)
  tri(x - 6, y - 2, x - 4, y - 8, x - 1, y - 4, c)
  tri(x + 6, y - 2, x + 4, y - 8, x + 1, y - 4, c)
end

local function eyes(x, y, c)
  pix(x - 2, y - 1, c)
  pix(x + 2, y - 1, c)
end

local DRAW = {
  chonk = function(x, y)
    elli(x, y + 2, 9, 6, 3)
    for i = -1, 1 do line(x + i * 4, y - 2, x + i * 4, y + 4, 2) end
    ears(x, y, 3)
    eyes(x, y, 0)
    if (core.f // 90) % 3 == 0 then print("NOM?", x - 8, y - 15, 12, false, 1, true) end
  end,
  zoomies = function(x, y)
    circ(x, y, 6, 0)
    ears(x, y, 0)
    local a = core.f / 4 -- spinning spiral eyes
    circb(x - 3, y - 1, 2, 4)
    circb(x + 3, y - 1, 2, 4)
    pix(x - 3 + math.floor(math.cos(a) + 0.5), y - 1 + math.floor(math.sin(a) + 0.5), 4)
    pix(x + 3 + math.floor(math.cos(-a) + 0.5), y - 1 + math.floor(math.sin(-a) + 0.5), 4)
  end,
  sparky = function(x, y, f)
    local tx = x - 7 * f -- lightning tail
    line(tx, y + 2, tx - 3 * f, y - 2, 4)
    line(tx - 3 * f, y - 2, tx, y - 4, 4)
    line(tx, y - 4, tx - 4 * f, y - 9, 4)
    circ(x, y, 6, 12)
    ears(x, y, 15)
    circ(x, y + 1, 3, 15)
    eyes(x, y, 9)
  end,
  floof = function(x, y)
    for i = 0, 5 do -- fluff
      local a = i * math.pi / 3 + core.f / 30
      circ(x + math.floor(7 * math.cos(a)), y + math.floor(6 * math.sin(a)), 3, 13)
    end
    circ(x, y, 7, 12)
    ears(x, y, 13)
    line(x - 3, y - 1, x - 1, y - 1, 14) -- unimpressed eyes
    line(x + 1, y - 1, x + 3, y - 1, 14)
    pix(x, y + 2, 2)
  end,
  schrod = function(x, y)
    if (core.f // 3) % 3 ~= 0 then -- the cat is there. Mostly.
      circ(x, y - 4, 4, 1)
      ears(x, y - 3, 1)
      eyes(x, y - 3, 5)
    end
    rect(x - 7, y - 1, 15, 8, 4)
    rectb(x - 7, y - 1, 15, 8, 3)
    line(x - 7, y - 1, x - 10, y - 4, 3) -- flaps
    line(x + 7, y - 1, x + 10, y - 4, 3)
  end,
}

--- Draws every cat: the "!" on the edge while warning, the cat otherwise.
--- @within cats
--- @param g table The game state.<br/>
function cats.draw(g)
  for _, m in ipairs(g.cats) do
    if m.mode == "warn" then
      if (m.t // 4) % 2 == 0 then
        print("!", core.clamp(m.x, 2, W - 6), core.clamp(m.y, 10, H - 8), 2, false, 1, true)
      end
    else
      DRAW[m.kind](math.floor(m.x), math.floor(m.y), m.dx < 0 and -1 or 1)
    end
  end
end
end
