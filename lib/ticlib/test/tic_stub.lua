-- tic_stub.lua (ticlib): headless TIC-80 API for plain-lua tests, run from the repo root.
--   local stub = dofile("lib/ticlib/test/tic_stub.lua")
--   stub.load("core.lua", "spells.lua")      -- dofile inc/<f> in order (as the .inc lists them)
--   stub.pmem[0]                              -- the persistent memory pmem() reads and writes
--   stub.held[A] = true; stub.step()          -- drive btn/btnp, advance a frame
--   stub.log("text")                          -- Lua's own print (TIC print is stubbed)
--   stub.calls.sfx                            -- list of {args} per stubbed call
local stub = {held = {}, prev = {}, calls = {}, log = print}

local function rec(name, ret)
  _G[name] = function(...)
    local c = stub.calls[name] or {}
    stub.calls[name] = c
    c[#c + 1] = {...}
    return ret
  end
end

for _, n in ipairs({"cls", "pix", "line", "rect", "rectb", "circ", "circb", "elli", "ellib",
  "tri", "trib", "textri", "ttri", "spr", "map", "clip", "sfx", "music", "poke", "poke1",
  "poke2", "poke4", "memcpy", "memset", "sync", "vbank", "trace", "exit", "reset", "mset",
  "fset"}) do
  rec(n)
end
for _, n in ipairs({"peek", "peek1", "peek2", "peek4", "mget"}) do rec(n, 0) end
rec("fget", false)

stub.pmem = {}
function pmem(i, v)
  if v then stub.pmem[i] = v end
  return stub.pmem[i] or 0
end
rec("key", false)
rec("keyp", false)

function print(text) return #tostring(text) * 6 end -- TIC print returns the text width
function font(text) return #tostring(text) * 8 end
function mouse() return 0, 0, false, false, false, 0, 0 end
function time() return (core and core.f or 0) * 1000 / 60 end
function tstamp() return os.time() end
function btn(id) return stub.held[id] or false end
function btnp(id) return (stub.held[id] and not stub.prev[id]) or false end

-- end of frame: btnp edges are relative to the previous step
function stub.step()
  stub.prev = {}
  for k, v in pairs(stub.held) do stub.prev[k] = v end
end

function stub.load(...)
  for _, f in ipairs({...}) do dofile("inc/" .. f) end
end

function stub.reset_calls() stub.calls = {} end

return stub
