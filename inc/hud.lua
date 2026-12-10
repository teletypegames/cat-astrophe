hud = {}

--- HUD: score, best, stage, item slots and the stage-up banner (heartbeat: step 4).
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
  rect(x, H - 20, 19, 19, 0)
  rectb(x, H - 20, 19, 19, held and 4 or 15)
  if not held then core.pal(function(c) return c == 0 and 0 or 15 end) end
  spr(id, x + 2, H - 18, 0, 1, 0, 0, 2, 2)
  core.pal()
  print(key, x + 21, H - 8, held and 4 or 15, false, 1, true)
end

--- Draws the top bar, the item slots and the stage-up banner.
--- @within hud
--- @param g table The game state.<br/>
function hud.draw(g)
  slot(1, "A", SPR_CATNIP, g.held.catnip)
  slot(29, "B", SPR_SPRAY, g.held.spray)
  shadow("SCORE " .. g.score, 2, 1, 12)
  local best = "BEST " .. g.best
  shadow(best, W - 2 - print(best, 0, -99), 1, 13)
  hud.cprint("STAGE " .. g.stage, 1, 4)
  if g.banner > 0 and (g.banner // 6) % 2 == 0 then
    hud.cprint("STAGE " .. g.stage .. "!", H // 2 - 20, 4, 2)
  end
end
end
