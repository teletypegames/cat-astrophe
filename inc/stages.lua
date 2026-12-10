stages = {}

--- Stages: score gates and spawn parameters per stage.
--- @section stages

do

--- The stage a score is in: STAGE_AT gates, then one more every OVERTIME points.
--- @within stages
--- @param score number The score.<br/>
--- @return number The stage, 1 or more.
function stages.of(score)
  local last = STAGE_AT[#STAGE_AT]
  if score >= last then return #STAGE_AT + math.floor((score - last) / OVERTIME) end
  local n = 1
  for i = 2, #STAGE_AT do
    if score >= STAGE_AT[i] then n = i end
  end
  return n
end

--- Spawn parameters of a stage: the gap between cats and, per unlocked cat, its weight and speed.
--- @within stages
--- @param n number The stage.<br/>
--- @return table {gap=, kinds={{cat=, w=, v=}, ...}}
function stages.params(n)
  local kinds, total = {}, 0
  for i = 1, math.min(n, #CATS) do
    local up = n - i
    local rate = RATE0 * (1 + RATE_UP * up)
    kinds[#kinds + 1] = {cat = CATS[i], w = rate, v = math.min(V_MAX, V0 * (1 + V_UP * up))}
    total = total + rate
  end
  return {gap = math.max(GAP_MIN, math.floor(1 / total)), kinds = kinds}
end
end
