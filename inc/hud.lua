hud = {}

--- HUD: score with its heartbeat, best, stage, item slots and the stage-up banner.
--- @section hud

do

--- Prints text centred on the screen, with a 1 px shadow.
--- @within hud
--- @param s string The text.<br/>
--- @param y number Top y.<br/>
--- @param c number Colour.<br/>
--- @param[opt] scale number Text scale (default 1).<br/>
--- @return number The text width.
function hud.cprint(s, y, c, scale)
  local w = print(s, 0, -99, c, false, scale or 1)
  local x = (W - w) // 2
  print(s, x + 1, y + 1, 0, false, scale or 1)
  print(s, x, y, c, false, scale or 1)
  return w
end

local function shadow(s, x, y, c)
  print(s, x + 1, y + 1, 0)
  print(s, x, y, c)
end

-- item slot bottom left: the item in colour when held, a dark ghost when not
local function slot(x, key, id, held)
  rect(x, H - 13, 12, 12, 0)
  rectb(x, H - 13, 12, 12, held and 4 or 15)
  if not held then core.pal(function(c) return c == 0 and 0 or 15 end) end
  spr(id, x + 2, H - 11, 0)
  core.pal()
  print(key, x + 13, H - 7, held and 4 or 15, false, 1, true)
end

-- heartbeat: lub, a DUB-frame pause, dub, rest; a beat every period frames
local BEAT0, BEAT_UP, BEAT_MIN, DUB = 60, 4, 28, 10 -- ponytail: tuned by ear

local function beating(g)
  return g.best > 0 and g.score >= g.best
end

--- Advances the heartbeat by one frame (it beats once the score reaches the best).
--- @within hud
--- @param g table The game state.<br/>
--- @return boolean True on the frame a lub lands.
function hud.thump(g)
  if not beating(g) then
    g.beat = nil
    return false
  end
  g.beat = (g.beat or 1) - 1
  if g.beat > 0 then return false end
  g.beat_p = math.max(BEAT_MIN, BEAT0 - BEAT_UP * (g.stage - 1))
  g.beat = g.beat_p
  return true
end

-- the score number: white; while beating, red with a big lub and a bold dub
local function score(g, x)
  local s = tostring(g.score)
  if not g.beat then return shadow(s, x, 1, 12) end
  local since = g.beat_p - g.beat
  if since < 6 then -- lub
    print(s, x + 1, 1, 0, false, 2)
    print(s, x, 0, 2, false, 2)
  elseif since >= DUB and since < DUB + 4 then -- dub
    for _, o in ipairs({{-1, 0}, {1, 0}, {0, -1}, {0, 1}}) do print(s, x + o[1], 1 + o[2], 2) end
    print(s, x, 1, 12)
  else
    shadow(s, x, 1, 2)
  end
end

--- Draws the top bar, the item slots and the stage-up banner.
--- @within hud
--- @param g table The game state.<br/>
function hud.draw(g)
  if g.beat then -- the screen's edge throbs red with the heart
    local since = g.beat_p - g.beat
    if since < 6 then
      rectb(0, 0, W, H, 2)
      rectb(1, 1, W - 2, H - 2, 2)
    elseif since >= DUB and since < DUB + 4 then
      rectb(0, 0, W, H, 2)
    end
  end
  slot(1, "A", SPR_CATNIP_S, g.held.catnip)
  slot(20, "B", SPR_SPRAY_S, g.held.spray)
  shadow("SCORE", 2, 1, 12)
  score(g, 2 + print("SCORE ", 0, -99))
  local best = "BEST " .. math.max(g.best, g.score)
  shadow(best, W - 2 - print(best, 0, -99), 1, g.score > g.best and g.best > 0 and 4 or 13)
  hud.cprint("STAGE " .. g.stage, 1, 4)
  if g.banner > 0 and (g.banner // 6) % 2 == 0 then
    hud.cprint("STAGE " .. g.stage .. "!", H // 2 - 20, 4, 2)
  end
end
end
