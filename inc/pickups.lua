pickups = {}

--- Pickups: catnip and the spray bottle.
--- @section pickups

do
local KINDS = {"catnip", "spray"} -- fixed order: the same random sequence every run with a seed
local GAP = {catnip = CATNIP_GAP, spray = SPRAY_GAP}
local SPR = {catnip = SPR_CATNIP, spray = SPR_SPRAY}

local function wait(kind)
  return math.random(GAP[kind][1], GAP[kind][2])
end

local function out(g, kind)
  for _, m in ipairs(g.pickups) do
    if m.kind == kind then return true end
  end
  return false
end

--- Fresh spawn timers for both kinds.
--- @within pickups
--- @param g table The game state.<br/>
function pickups.reset(g)
  g.ptimer = {catnip = wait("catnip"), spray = wait("spray")}
end

--- Sends one pickup across the screen through a random point of the middle (not aimed).
--- @within pickups
--- @param g table The game state.<br/>
--- @param kind string "catnip" or "spray".<br/>
function pickups.spawn(g, kind)
  local m = {kind = kind, pat = "line", s = 0, v = PICK_V, mode = "run", seen = false}
  m.ox, m.oy = paths.edge()
  paths.aim(m, math.random(math.floor(W / 4), math.floor(W * 3 / 4)), math.random(math.floor(H / 4), math.floor(H * 3 / 4)))
  paths.place(m)
  g.pickups[#g.pickups + 1] = m
end

--- Runs each kind's timer while that kind is neither held nor out, moves the pickups, collects the touched ones.
--- @within pickups
--- @param g table The game state.<br/>
function pickups.update(g)
  for _, kind in ipairs(KINDS) do
    if not g.held[kind] and not out(g, kind) then
      g.ptimer[kind] = g.ptimer[kind] - 1
      if g.ptimer[kind] <= 0 then
        pickups.spawn(g, kind)
        g.ptimer[kind] = wait(kind)
      end
    end
  end
  for i = #g.pickups, 1, -1 do
    local m = g.pickups[i]
    m.s = m.s + m.v
    paths.place(m)
    if core.near(m, g.mouse, HIT_PICK) then
      table.remove(g.pickups, i)
      g.held[m.kind] = true
      core.sfx(SFX_PICK, 20)
    elseif (m.seen and paths.off(m)) or m.s > paths.MAX_S then
      table.remove(g.pickups, i)
    end
  end
end

--- Draws the pickups, bobbing, with a twinkle.
--- @within pickups
--- @param g table The game state.<br/>
function pickups.draw(g)
  for _, m in ipairs(g.pickups) do
    local x, y = math.floor(m.x) - 8, math.floor(m.y) - 8 + (math.floor(core.f / 10)) % 2
    spr(SPR[m.kind], x, y, KEY, 1, 0, 0, 2, 2)
    local t = (math.floor(core.f / 6)) % 4
    if t < 2 then pix(x + 2 + t * 11, y + 1 + t * 3, 12) end
  end
end
end
