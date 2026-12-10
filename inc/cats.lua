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

-- sprite and frames per walk step (lazy Floof ambles, Zoomies scrambles)
local LOOK = {
  chonk = {SPR_CHONK, 10}, zoomies = {SPR_ZOOMIES, 5}, sparky = {SPR_SPARKY, 6},
  floof = {SPR_FLOOF, 12}, schrod = {SPR_SCHROD, 8},
}

local function draw_cat(m)
  local look = LOOK[m.kind]
  local id = look[1] + (core.f // look[2]) % 2 * 2
  if m.kind == "schrod" and (core.f // 3) % 3 == 0 then id = SPR_SCHROD_EMPTY end -- there. Mostly.
  local x, y = math.floor(m.x) - 8, math.floor(m.y) - 8
  spr(id, x, y, 0, 1, m.dx < 0 and 1 or 0, 0, 2, 2)
  if m.kind == "chonk" and (core.f // 90) % 3 == 0 then print("NOM?", x, y - 7, 12, false, 1, true) end
end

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
      draw_cat(m)
    end
  end
end
end
