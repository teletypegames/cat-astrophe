paths = {MAX_S = 2 * (W + H)}

--- Paths: the four movement shapes as pure functions of the distance travelled.
--- @section paths

do
local CIRCLE_R, CIRCLE_K = 14, 9 -- R/K > 1: the forward drift is overtaken, real loops
local ZIGZAG_A, ZIGZAG_P = 12, 40 -- amplitude, px of s per full zig + zag
local WAVY_A, WAVY_K = 18, 16

-- crouch, leap l1, crouch, leap l2, then just run; s counts frames x v throughout
local function leap(m, s)
  local crouch, base = LEAP_CROUCH * m.v, 0
  for _, l in ipairs({m.l1, m.l2}) do
    if s < crouch then return base, 0, 0 end
    s = s - crouch
    local air = l / LEAP_AIR
    if s < air then
      local p = s / air
      return base + l * p, 0, (8 + l / 10) * math.sin(math.pi * p)
    end
    s = s - air
    base = base + l
  end
  return base + s, 0, 0
end

-- along / side of the travel direction after s px, and the height; side(0) = 0 for every shape
local function shape(m, s)
  local pat = m.pat
  if pat == "circle" then
    local a = s / CIRCLE_K
    return s + CIRCLE_R * math.sin(a), CIRCLE_R * (1 - math.cos(a)), 0
  elseif pat == "zigzag" then
    local p = (s / ZIGZAG_P + 0.25) % 1
    return s, ZIGZAG_A * (1 - 4 * math.abs(p - 0.5)), 0
  elseif pat == "wavy" then
    return s, WAVY_A * math.sin(s / WAVY_K), 0
  elseif pat == "leap" then
    return leap(m, s)
  end
  return s, 0, 0
end

--- Position of a mover after s px along its path.
--- @within paths
--- @param m table The mover (ox, oy, dx, dy, pat; v, l1, l2 for "leap").<br/>
--- @param s number Distance travelled.<br/>
--- @return number x on the floor
--- @return number y on the floor
--- @return number z height above the floor
function paths.pos(m, s)
  local along, side, z = shape(m, s)
  return m.ox + m.dx * along - m.dy * side, m.oy + m.dy * along + m.dx * side, z
end

--- Moves a mover to its current s; marks it seen once it is on screen.
--- @within paths
--- @param m table The mover.<br/>
function paths.place(m)
  m.x, m.y, m.z = paths.pos(m, m.s)
  if m.x >= 0 and m.x < W and m.y >= 0 and m.y < H then m.seen = true end
end

--- A random point MARGIN px outside the screen, uniform along its border.
--- @within paths
--- @return number x
--- @return number y
function paths.edge()
  local r = math.random() * 2 * (W + H)
  if r < W then return r, -MARGIN end
  r = r - W
  if r < W then return r, H + MARGIN end
  r = r - W
  if r < H then return -MARGIN, r end
  return W + MARGIN, r - H
end

--- Points a mover from its origin at a target.
--- @within paths
--- @param m table The mover (ox, oy).<br/>
--- @param tx number Target x.<br/>
--- @param ty number Target y.<br/>
function paths.aim(m, tx, ty)
  local x, y = tx - m.ox, ty - m.oy
  local len = math.sqrt(x * x + y * y)
  if len < 1 then x, y, len = 1, 0, 1 end
  m.dx, m.dy = x / len, y / len
end

--- Leap lengths for a "leap" mover (after paths.aim): the 1st lands on the target, the 2nd carries it out past the far edge.
--- @within paths
--- @param m table The mover (ox, oy, dx, dy).<br/>
--- @param tx number Target x.<br/>
--- @param ty number Target y.<br/>
function paths.leaps(m, tx, ty)
  m.l1 = math.max(1, math.sqrt((tx - m.ox) ^ 2 + (ty - m.oy) ^ 2))
  local out = math.huge -- where the line leaves the screen grown by OUT + 2 (slab method)
  for _, a in ipairs({{m.ox, m.dx, W}, {m.oy, m.dy, H}}) do
    if a[2] ~= 0 then
      local t1, t2 = (-OUT - 2 - a[1]) / a[2], (a[3] + OUT + 2 - a[1]) / a[2]
      out = math.min(out, math.max(t1, t2))
    end
  end
  m.l2 = math.max(8, out - m.l1)
end

--- Whether a mover is out of sight (more than OUT px outside the screen).
--- @within paths
--- @param m table The mover (x, y).<br/>
--- @return boolean
function paths.off(m)
  return m.x < -OUT or m.x > W + OUT or m.y < -OUT or m.y > H + OUT
end
end
