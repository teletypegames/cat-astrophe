-- smoke.lua: runs the built cart headless (make build first).
--   lua tests/smoke.lua [cat-astrophe.lua]
-- Fails on any runtime error; grows into whole runs once the game scene exists.
local stub = dofile("tests/tic_stub.lua")
dofile(arg[1] or "cat-astrophe.lua")

for _ = 1, 120 do
  TIC()
  stub.step()
end
assert(core.scene == scenes.title, "did not boot into the title")
stub.log("smoke ok: " .. core.f .. " frames")
