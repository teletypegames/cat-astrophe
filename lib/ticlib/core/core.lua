--- Core: the frame counter, clamp and the scene loop (ticlib core/core).
-- Comes after the game's own core.lua in the cart's .inc; adds to the game's core table (or makes it).
-- A scene is a table {enter=fn(args)|nil, update=fn(), draw=fn()}; TIC() calls core.go once and then core.tick each frame.
--- @section core
core = core or {}
core.f = core.f or 0

do
--- Clamps a value to a range.
--- @within core
--- @param v number The value.<br/>
--- @param lo number Lower bound.<br/>
--- @param hi number Upper bound.<br/>
--- @return number v limited to lo..hi.
function core.clamp(v, lo, hi)
  return math.max(lo, math.min(hi, v))
end

--- Switches to a scene and calls its enter function, if any.
--- @within core
--- @param scene table The scene table (enter, update, draw).<br/>
--- @param[opt] args table Arguments for the scene's enter (default empty table).<br/>
function core.go(scene, args)
  core.scene = scene
  if scene.enter then scene.enter(args or {}) end
end

--- Advances the frame counter and runs the current scene's update and draw.
--- @within core
function core.tick()
  core.f = core.f + 1
  core.scene.update()
  core.scene.draw()
end
end
