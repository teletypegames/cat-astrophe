cats = {}

--- Cats: spawning, the five cat types, trance and flee.
--- @section cats

do
local PATS = {"line", "leap", "circle", "zigzag", "wavy"} -- Schrodinger picks one at spawn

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
  if m.pat == "leap" then paths.leaps(m, g.mouse.x, g.mouse.y) end
  paths.place(m)
  g.cats[#g.cats + 1] = m
  core.sfx(SFX_MEOW, 30, k.cat.note)
end

-- a paw print every PRINT_EVERY frames, left and right of the path in turn
local PRINT_EVERY, PRINTS_MAX = 16, 48
local function pawprint(g, m)
  m.pt = (m.pt or 0) + 1
  if m.pt % PRINT_EVERY ~= 0 then return end
  local side = (math.floor(m.pt / PRINT_EVERY)) % 2 * 4 - 2
  g.prints[#g.prints + 1] = {x = math.floor(m.x - m.dy * side), y = math.floor(m.y + 5 + m.dx * side), t = core.f}
  if #g.prints > PRINTS_MAX then table.remove(g.prints, 1) end
end

--- Spawns on the stage's clock, moves every cat by its mode, retires the gone ones (+1 score each).
--- @within cats
--- @param g table The game state.<br/>
function cats.update(g)
  g.gap = g.gap - 1
  if g.gap <= 0 and #g.cats < MAX_CATS then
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
      m.t = math.max(0, m.t - 1)
    end
    paths.place(m)
    if m.seen and m.z == 0 and (m.mode == "run" or m.mode == "flee") then pawprint(g, m) end
    if (m.seen and paths.off(m)) or (m.mode == "flee" and m.s <= 0) or m.s > paths.MAX_S then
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
    if m.mode == "run" and m.z < 3 and core.near(m, g.mouse, HIT_CAT) then return m end
  end
end

--- Catnip: every arrived running (or already tranced) cat freezes for TRANCE_T, harmless.
--- @within cats
--- @param g table The game state.<br/>
function cats.trance(g)
  for _, m in ipairs(g.cats) do
    if m.mode == "run" or m.mode == "trance" then m.mode, m.t = "trance", TRANCE_T end
  end
end

--- Spray: every arrived cat, tranced ones too, flees back along its own path.
--- @within cats
--- @param g table The game state.<br/>
function cats.scare(g)
  for _, m in ipairs(g.cats) do
    if m.mode ~= "warn" then m.mode, m.t = "flee", 40 end
  end
end

-- sprite and frames per walk step (lazy Floof ambles, Zoomies scrambles)
local LOOK = {
  chonk = {SPR_CHONK, 10}, boing = {SPR_BOING, 8}, zoomies = {SPR_ZOOMIES, 5}, sparky = {SPR_SPARKY, 6},
  floof = {SPR_FLOOF, 12}, schrod = {SPR_SCHROD, 8},
}
local RAINBOW = {2, 3, 4, 5, 11, 10, 9, 1}

local function draw_cat(m)
  local look = LOOK[m.kind]
  local x, y = math.floor(m.x) - 8, math.floor(m.y) - 8
  local flip = m.dx < 0 and 1 or 0
  local step = look[2]
  if m.mode == "flee" then flip, step = 1 - flip, 3 end -- backwards, scrambling
  local id = look[1] + (math.floor(core.f / step)) % 2 * 2
  if m.z > 0 then -- airborne: a shadow on the floor, the cat above it
    elli(math.floor(m.x), math.floor(m.y) + 6, 5, 2, 15)
    y = y - math.floor(m.z)
  end
  if m.kind == "boing" then
    id = SPR_BOING + (m.z > 0 and 2 or 0)
    if m.z == 0 and m.mode == "run" then x = x + (math.floor(core.f / 4)) % 2 end -- the pre-pounce butt wiggle
  end
  if m.kind == "schrod" and (math.floor(core.f / 3)) % 3 == 0 then id = SPR_SCHROD_EMPTY end -- there. Mostly.

  if m.mode == "trance" then
    local ph = math.floor(m.ox + m.oy) -- each cat trips on its own beat
    id = look[1] -- too blissed out to walk
    x = x + math.floor(2 * math.sin(core.f / 8 + ph) + 0.5)
    y = y + math.floor(math.sin(core.f / 5 + ph) + 0.5)
    core.pal(function(c) return (c == KEY or c == 0) and c or RAINBOW[(c + math.floor(core.f / 4) + ph) % #RAINBOW + 1] end)
    spr(id, x, y, KEY, 1, flip, 0, 2, 2)
    core.pal()
    if (math.floor(core.f / 40) + ph) % 3 == 0 then print("mrrrow~", x - 4, y - 7, RAINBOW[(math.floor(core.f / 3)) % #RAINBOW + 1], false, 1, true) end
    return
  end
  if m.mode == "flee" then
    x = x + (core.f % 2) -- shaking
    core.pal(function(c) return c == KEY and KEY or 12 end) -- bristled: a white fuzz around it
    for _, o in ipairs({{-1, 0}, {1, 0}, {0, -1}, {0, 1}}) do spr(id, x + o[1], y + o[2], KEY, 1, flip, 0, 2, 2) end
    core.pal()
    spr(id, x, y, KEY, 1, flip, 0, 2, 2)
    if m.t > 0 then print("HSSS!", x, y - 7, 2, false, 1, true) end
    return
  end
  spr(id, x, y, KEY, 1, flip, 0, 2, 2)
  if m.kind == "chonk" and (math.floor(core.f / 90)) % 3 == 0 then print("NOM?", x, y - 7, 12, false, 1, true) end
end

--- Draws every cat: the "!" on the edge while warning, the cat otherwise.
--- @within cats
--- @param g table The game state.<br/>
function cats.draw(g)
  for _, m in ipairs(g.cats) do
    if m.mode == "warn" then
      hud.warn(m.x, m.y, m.t)
    else
      draw_cat(m)
    end
  end
end
end
