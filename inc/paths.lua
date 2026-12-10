paths = {MAX_S = 2 * (W + H)}

--- Paths: the four movement shapes as pure functions of the distance travelled.
--- @section paths

do
local CIRCLE_R, CIRCLE_K = 14, 9 -- R/K > 1: the forward drift is overtaken, real loops
local ZIGZAG_A, ZIGZAG_P = 12, 40 -- amplitude, px of s per full zig + zag
local WAVY_A, WAVY_K = 18, 16

-- along / side of the travel direction after s px; side(0) = 0 for every shape
local function shape(pat, s)
  if pat == "circle" then
    local a = s / CIRCLE_K
    return s + CIRCLE_R * math.sin(a), CIRCLE_R * (1 - math.cos(a))
  elseif pat == "zigzag" then
    local p = (s / ZIGZAG_P + 0.25) % 1
    return s, ZIGZAG_A * (1 - 4 * math.abs(p - 0.5))
  elseif pat == "wavy" then
    return s, WAVY_A * math.sin(s / WAVY_K)
  end
  return s, 0
end

--- Position of a mover after s px along its path.
--- @within paths
--- @param m table The mover (ox, oy, dx, dy, pat).<br/>
--- @param s number Distance travelled.<br/>
--- @return number x
--- @return number y
function paths.pos(m, s)
  local along, side = shape(m.pat, s)
  return m.ox + m.dx * along - m.dy * side, m.oy + m.dy * along + m.dx * side
end

--- Moves a mover to its current s; marks it seen once it is on screen.
--- @within paths
--- @param m table The mover.<br/>
function paths.place(m)
  m.x, m.y = paths.pos(m, m.s)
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

--- Whether a mover is out of sight (more than OUT px outside the screen).
--- @within paths
--- @param m table The mover (x, y).<br/>
--- @return boolean
function paths.off(m)
  return m.x < -OUT or m.x > W + OUT or m.y < -OUT or m.y > H + OUT
end
end
