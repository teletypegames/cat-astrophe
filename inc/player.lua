player = {}

--- Player: the mouse in its cheese-wedge helmet, moved with the arrows.
--- @section player

do
local EDGE = 8 -- half the sprite: the mouse stays whole on screen

--- A fresh mouse in the middle of the screen.
--- @within player
--- @return table {x=, y=, face=1|-1}
function player.new()
  return {x = W / 2, y = H / 2, face = 1, moving = false}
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
  mo.moving = inp.dx ~= 0 or inp.dy ~= 0
end

--- Draws the mouse: the run cycle while moving, standing still otherwise; dead = squashed flat.
--- @within player
--- @param mo table The mouse.<br/>
--- @param dead boolean True during the death freeze.<br/>
function player.draw(mo, dead)
  local id = SPR_MOUSE
  if dead then
    id = SPR_MOUSE_DEAD
  elseif mo.moving then
    id = SPR_MOUSE + (math.floor(core.f / 5)) % 2 * 2
  end
  spr(id, math.floor(mo.x) - 8, math.floor(mo.y) - 8, KEY, 1, mo.face < 0 and 1 or 0, 0, 2, 2)
end
end
