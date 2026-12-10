--- Main: the TIC-80 entry point.
--- @section main

--- TIC-80 frame callback: on the first frame seeds the RNG and enters the title scene, then ticks the current scene.
--- @within main
function TIC()
  if not core.scene then
    math.randomseed(tstamp())
    core.go(scenes.splash)
  end
  core.tick()
end
