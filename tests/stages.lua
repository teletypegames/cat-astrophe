-- stages.lua: lua tests/stages.lua (from the repo root)
local stub = dofile("lib/ticlib/test/tic_stub.lua")
stub.load("core.lua", "../lib/ticlib/core/core.lua", "stages.lua")

local gates = {[0] = 1, [9] = 1, [10] = 2, [24] = 2, [25] = 3, [45] = 4, [69] = 4,
  [70] = 5, [99] = 5, [100] = 6, [129] = 6, [130] = 7, [400] = 16}
assert(#STAGE_AT == #CATS, "one stage gate per cat")
assert(stages.params(2).kinds[2].cat.name == "boing", "stage 2 is not Boing")
for score, n in pairs(gates) do
  assert(stages.of(score) == n, "score " .. score .. ": stage " .. stages.of(score) .. ", want " .. n)
end

local prev
for n = 1, 30 do
  local p = stages.params(n)
  assert(#p.kinds == math.min(n, #CATS), "stage " .. n .. " has " .. #p.kinds .. " cat kinds")
  assert(p.gap >= GAP_MIN, "gap under GAP_MIN")
  assert(math.type(p.gap) == "integer", "gap is not whole frames")
  for i, k in ipairs(p.kinds) do
    assert(k.cat == CATS[i], "kinds out of order")
    assert(k.v <= V_MAX, "speed over V_MAX")
    if prev and prev.kinds[i] then
      local o = prev.kinds[i]
      assert(k.w > o.w, "stage " .. n .. ": " .. k.cat.name .. " does not spawn more")
      assert(k.v >= o.v, "stage " .. n .. ": " .. k.cat.name .. " slowed down")
    end
  end
  if prev then assert(p.gap <= prev.gap, "gap grew at stage " .. n) end
  prev = p
end
assert(stages.params(1).kinds[1].cat.name == "chonk", "stage 1 is not chonk only")
assert(stages.params(40).kinds[1].v == V_MAX, "overtime speed is not capped")

stub.log("stages ok")
