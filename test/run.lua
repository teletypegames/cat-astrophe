-- The self-test of ticlib, run from the lib's root: lua test/run.lua
-- Loads core/ and ttg/ on the headless stub and checks the scene loop and the logo screen.
local stub = dofile("test/tic_stub.lua")
W, H, A, B = 240, 136, 4, 5
dofile("core/core.lua")
dofile("ttg/ttg.lua")
local n = 0
local function check(ok, what)
  n = n + 1
  if not ok then error("FAIL: " .. what, 2) end
end

check(core.f == 0 and core.clamp(5, 0, 3) == 3 and core.clamp(-1, 0, 3) == 0 and core.clamp(2, 0, 3) == 2, "clamp")

local log = {}
local scene = {
  enter = function(a) log[#log + 1] = "enter " .. (a.x or "-") end,
  update = function() log[#log + 1] = "update" end,
  draw = function() log[#log + 1] = "draw" end,
}
core.go(scene, {x = "1"})
core.tick()
check(core.scene == scene and core.f == 1, "go, tick")
check(table.concat(log, ",") == "enter 1,update,draw", "the scene's calls: " .. table.concat(log, ","))
core.go({update = function() end, draw = function() end})
check(core.scene.enter == nil, "a scene without enter")

-- a game's core table keeps its own fields when core/core.lua comes after it
core = {f = 7, mine = true}
dofile("core/core.lua")
check(core.f == 7 and core.mine and core.go, "core/core.lua adds to the game's core table")

-- the logo screen: a button before frame 21 does not skip, after it does; wait moves on by itself
local next_scene = {update = function() end, draw = function() end}
local pressed = false
local s = ttg.screen({text = "PRESENTS", skip = function() return pressed end, after = function() return next_scene end})
core.go(s)
pressed = true
for _ = 1, 20 do core.tick() end
check(core.scene == s, "no skip in the first 20 frames")
core.tick()
check(core.scene == next_scene, "a button skips after them")
stub.reset_calls()
s.draw()
local m = stub.calls.map[1]
check(m[1] == 30 and m[2] == 0 and m[3] == 17 and m[4] == 13 and m[5] == 52 and m[6] == 18, "the logo under the text")
ttg.MX, ttg.MY = 2, 3
local w = ttg.screen({wait = 3, skip = function() return false end, after = function() return next_scene end})
core.go(w)
stub.reset_calls()
w.draw()
check(stub.calls.map[1][1] == 2 and stub.calls.map[1][6] == 16, "a moved logo, centred without text")
for _ = 1, 3 do core.tick() end
check(core.scene == next_scene, "wait moves on")

-- tiles from TILE0, laid into the map once
ttg.TILE0 = 16
stub.reset_calls()
ttg.logo(0, 0)
ttg.logo(0, 0)
local ms = stub.calls.mset
check(#ms == 17 * 13 and ms[1][1] == 2 and ms[1][2] == 3 and ms[1][3] == 16 and ms[18][3] == 33 and ms[18][2] == 4, "the tiles laid once")
check(#stub.calls.map == 2, "drawn each time")

check(pmem(1, 9) == 9 and pmem(1) == 9 and pmem(2) == 0, "the stub's pmem")
stub.held[A] = true
check(btn(A) and btnp(A), "btnp on the press")
stub.step()
check(btn(A) and not btnp(A), "btnp only once")

stub.log("ticlib: " .. n .. " checks OK")
