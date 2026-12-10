player = {}

--- Player: the mouse in its cheese-wedge helmet, moved with the arrows.
--- @section player

do
local EDGE = 6 -- the mouse stays this far inside the screen

--- A fresh mouse in the middle of the screen.
--- @within player
--- @return table {x=, y=, face=1|-1}
function player.new()
  return {x = W / 2, y = H / 2, face = 1}
end

--- Moves the mouse by this frame's input (diagonals as fast as straight runs).
--- @within player
--- @param mo table The mouse.<br/>
--- @param inp table This frame's input (core.input).<br/>
function player.update(mo, inp)
  local v = (inp.dx ~= 0 and inp.dy ~= 0) and MOUSE_V * 0.7071 or MOUSE_V
  mo.x = core.clamp(mo.x + inp.dx * v, EDGE, W - EDGE)
  mo.y = core.clamp(mo.y + inp.dy * v, EDGE, H - EDGE)
  if inp.dx ~= 0 then mo.face = inp.dx end
end

--- Draws the mouse; dead = squashed flat with X eyes.
--- @within player
--- @param mo table The mouse.<br/>
--- @param dead boolean True during the death freeze.<br/>
function player.draw(mo, dead)
  local x, y, f = math.floor(mo.x), math.floor(mo.y), mo.face
  if dead then
    elli(x, y + 2, 7, 2, 14)
    print("x x", x - 7, y - 2, 2, false, 1, true)
    return
  end
  line(x - 5 * f, y + 1, x - 9 * f, y - 2 + (core.f // 8) % 2, 2) -- tail
  elli(x, y + 1, 5, 3, 14)                -- body
  circ(x + 3 * f, y - 1, 3, 14)           -- head
  circ(x + 1 * f, y - 4, 2, 13)           -- ear
  pix(x + 5 * f, y - 1, 0)                -- eye
  pix(x + 6 * f, y + 1, 2)                -- nose
  tri(x, y - 5, x + 6 * f, y - 5, x + 3 * f, y - 9, 4) -- cheese helmet
  pix(x + 3 * f, y - 6, 3)
end
end
