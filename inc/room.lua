room = {}

--- Room: the kitchen floor (tile map), its props, the cats' paw prints, the trance shimmer.
--- @section room

do
local RAINBOW = {2, 3, 4, 5, 11, 10, 9, 1}
local PRINT_T, PRINT_DARK = 300, 90 -- frames a paw print lasts, and stays dark
local laid = false

-- 16x16 checker of plain and hatched linoleum, once into map RAM
local function lay()
  for y = 0, 16 do
    for x = 0, 29 do
      mset(x, y, (math.floor(x / 2) + math.floor(y / 2)) % 2 == 0 and TILE_FLOOR or TILE_HATCH)
    end
  end
  laid = true
end

--- Draws the tiled floor from screen y `top` (a multiple of 8) down.
--- @within room
--- @param top number Top y.<br/>
--- @param[opt] shimmer boolean True cycles the hatching through the rainbow (catnip in the air).<br/>
function room.floor(top, shimmer)
  if not laid then lay() end
  local row = math.floor(top / 8)
  if shimmer then core.pal(function(c) return c == 6 and RAINBOW[(math.floor(core.f / 6)) % #RAINBOW + 1] or c end) end
  map(0, row, 30, 17 - row, 0, row * 8)
  core.pal()
end

local function rug() -- two thin dark rings: a hint of a rug, nothing to dodge by eye
  for _, r in ipairs({42, 35}) do ellib(120, 72, r, math.floor(r / 2), 1) end
end

local function bowls()
  elli(214, 124, 11, 4, 2) -- food bowl
  elli(214, 121, 9, 2, 3)
  pix(210, 121, 4)
  pix(216, 120, 4)
  pix(219, 122, 4)
  print("CAT", 206, 124, 12, false, 1, true)
  elli(190, 124, 8, 3, 9) -- water bowl
  elli(190, 122, 6, 2, 11)
end

local function yarn()
  for i = 0, 10 do -- the thread, swaying a little
    local x = 26 + i * 4
    local y0 = 31 + math.floor(2 * math.sin(i + core.f / 40) + 0.5)
    local y1 = 31 + math.floor(2 * math.sin(i + 1 + core.f / 40) + 0.5)
    line(x, y0, x + 4, y1, 2)
  end
  circ(20, 28, 6, 2)
  line(15, 25, 25, 31, 1)
  line(16, 32, 24, 24, 1)
  line(14, 28, 26, 28, 1)
end

local function fish()
  line(8, 97, 12, 100, 12) -- tail
  line(8, 103, 12, 100, 12)
  line(12, 100, 28, 100, 12)
  for x = 15, 25, 3 do line(x, 97, x, 103, 12) end
  tri(28, 96, 28, 104, 33, 100, 12) -- head: wide at the spine, nose out
  pix(30, 99, 0)
end

local function paw(x, y, c)
  rect(x, y, 2, 2, c)
  pix(x - 1, y - 1, c)
  pix(x, y - 2, c)
  pix(x + 1, y - 2, c)
  pix(x + 2, y - 1, c)
end

--- Draws the whole game floor: tiles (shimmering while any cat is tranced), props, paw prints.
--- @within room
--- @param g table The game state.<br/>
function room.draw(g)
  local shimmer = false
  for _, m in ipairs(g.cats) do shimmer = shimmer or m.mode == "trance" end
  room.floor(0, shimmer)
  rug()
  bowls()
  yarn()
  fish()
  for _, p in ipairs(g.prints) do
    local age = core.f - p.t
    if age < PRINT_T then paw(p.x, p.y, age < PRINT_DARK and 8 or 6) end
  end
end
end
