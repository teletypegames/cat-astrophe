-- paths.lua: lua tests/paths.lua (from the repo root)
local stub = dofile("lib/ticlib/test/tic_stub.lua")
stub.load("core.lua", "../lib/ticlib/core/core.lua", "paths.lua")

local function near(a, b) return math.abs(a - b) < 1e-6 end
local PATS = {"line", "leap", "circle", "zigzag", "wavy"}

math.randomseed(1)
for _ = 1, 200 do
  local x, y = paths.edge()
  local out = x == -MARGIN or x == W + MARGIN or y == -MARGIN or y == H + MARGIN
  assert(out, "edge point not MARGIN outside: " .. x .. "," .. y)
end

for _, pat in ipairs(PATS) do
  for _ = 1, 50 do
    local m = {pat = pat, s = 0, v = 1.3}
    m.ox, m.oy = paths.edge()
    local tx, ty = math.random(20, W - 20), math.random(20, H - 20)
    paths.aim(m, tx, ty)
    paths.leaps(m, tx, ty)
    assert(near(m.dx * m.dx + m.dy * m.dy, 1), "aim is not a unit vector")
    paths.place(m)
    assert(near(m.x, m.ox) and near(m.y, m.oy), pat .. ": s=0 is not the origin")
    assert(paths.off(m) and not m.seen, pat .. ": spawn point visible")

    -- run until gone: it must cross the screen and leave
    local steps = 0
    repeat
      m.s = m.s + m.v
      paths.place(m)
      steps = steps + 1
    until (m.seen and paths.off(m)) or m.s > paths.MAX_S
    assert(m.seen, pat .. ": never came on screen")
    assert(m.s <= paths.MAX_S, pat .. ": never left")

    -- flee from halfway: retraces back to the origin and is off there
    m.s = m.s / 2
    paths.place(m)
    local fx, fy = {}, {}
    local s = m.s
    while s > 0 do
      fx[#fx + 1], fy[#fy + 1] = paths.pos(m, s)
      s = s - FLEE_MUL * m.v
    end
    local bx, by = paths.pos(m, 0)
    assert(near(bx, m.ox) and near(by, m.oy), pat .. ": flee does not end at the origin")
    m.x, m.y = bx, by
    assert(paths.off(m), pat .. ": origin is not off screen")
  end
end

-- the shapes differ from each other (distinct movement)
local base = {ox = 0, oy = 0, dx = 1, dy = 0, v = 1, l1 = 60, l2 = 120}
for i = 1, #PATS do
  for j = i + 1, #PATS do
    local a = setmetatable({pat = PATS[i]}, {__index = base})
    local b = setmetatable({pat = PATS[j]}, {__index = base})
    local diff = 0
    for s = 0, 100, 5 do
      local ax, ay = paths.pos(a, s)
      local bx, by = paths.pos(b, s)
      diff = math.max(diff, math.abs(ax - bx) + math.abs(ay - by))
    end
    assert(diff > 5, PATS[i] .. " and " .. PATS[j] .. " move alike")
  end
end

-- circle really loops: x goes backwards somewhere
local c = setmetatable({pat = "circle"}, {__index = base})
local back, px = false, 0
for s = 1, 60 do
  local x = paths.pos(c, s)
  back = back or x < px
  px = x
end
assert(back, "circle does not loop")

-- leap: crouches still, lands exactly where it aimed, airborne in between, out past the edge
for _ = 1, 50 do
  local m = {pat = "leap", s = 0, v = 1 + math.random()}
  m.ox, m.oy = paths.edge()
  local tx, ty = math.random(20, W - 20), math.random(20, H - 20)
  paths.aim(m, tx, ty)
  paths.leaps(m, tx, ty)
  local crouch, air1 = LEAP_CROUCH * m.v, m.l1 / LEAP_AIR
  local x0, y0, z0 = paths.pos(m, crouch * 0.9)
  assert(near(x0, m.ox) and near(y0, m.oy) and z0 == 0, "leap moves while crouching")
  local _, _, zm = paths.pos(m, crouch + air1 / 2)
  assert(zm > 8, "leap does not leave the floor")
  local lx, ly, lz = paths.pos(m, crouch + air1 + 0.001)
  assert(math.abs(lx - tx) < 0.1 and math.abs(ly - ty) < 0.1 and lz == 0, "leap misses the target")
  local ex, ey = paths.pos(m, 2 * crouch + air1 + m.l2 / LEAP_AIR + 0.001)
  assert(paths.off({x = ex, y = ey}), "the 2nd leap does not carry it off screen")
end

stub.log("paths ok")
