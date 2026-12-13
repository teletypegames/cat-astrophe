--- TTG: the Teletype Games logo and the logo screens (the boot splash, the credits) (ticlib ttg/ttg).
-- The game gives: W, H (the screen size), core.go (core/core.lua), and the logo, a Paint export of the game's
-- assets_src/ttg_logo.aseprite: either 17x13 cells of its map at ttg.MX, ttg.MY (default 30, 0), or 17x13 tiles
-- from ttg.TILE0 row by row (the game sets ttg.TILE0), laid into the map RAM at ttg.MX, ttg.MY on the first draw.
--- @section ttg
ttg = {MX = 30, MY = 0}

do
  local TW, TH = 17, 13 -- the logo's size in map cells
  local laid = false

  --- Draws the TTG pixel logo (136x104) with its top-left corner at x, y.
  --- @within ttg
  --- @param x number Left x.<br/>
  --- @param y number Top y.<br/>
  function ttg.logo(x, y)
    if ttg.TILE0 and not laid then
      for r = 0, TH - 1 do
        for c = 0, TW - 1 do mset(ttg.MX + c, ttg.MY + r, ttg.TILE0 + r * TW + c) end
      end
      laid = true
    end
    map(ttg.MX, ttg.MY, TW, TH, x, y)
  end

  --- Makes a logo scene: black, the logo centred under an optional line of text.
  --- @within ttg
  --- @param o table {text=<string|nil>, wait=<frames, nil: until a button>, skip=fn()->bool (a button this frame), after=fn()->scene}.<br/>
  --- @return table A scene (enter, update, draw).
  function ttg.screen(o)
    local t = 0
    return {
      enter = function() t = 0 end,
      update = function()
        t = t + 1
        local pressed = o.skip() -- read the pad every frame, so a held button cannot skip the next screen too
        if (o.wait and t >= o.wait) or (t > 20 and pressed) then core.go(o.after()) end
      end,
      draw = function()
        cls(0)
        local y = math.floor((H - TH * 8) / 2)
        if o.text then
          print(o.text, math.floor((W - print(o.text, 0, -99)) / 2), 6, 12)
          y = 18
        end
        ttg.logo(math.floor((W - TW * 8) / 2), y)
      end,
    }
  end
end
