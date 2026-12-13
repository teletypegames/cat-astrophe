--- TTG: the Teletype Games logo and the logo screens (the boot splash, the credits) (ticlib ttg/ttg).
-- The game gives: W, H (the screen size), core.go (core/core.lua), and the logo in its map: 17x13 cells at ttg.MX, ttg.MY
-- (default 30, 0), a Paint export of the game's assets_src/ttg_logo.aseprite.
--- @section ttg
ttg = {MX = 30, MY = 0}

do
  local TW, TH = 17, 13 -- the logo's size in map cells

  --- Draws the TTG pixel logo (136x104) with its top-left corner at x, y.
  --- @within ttg
  --- @param x number Left x.<br/>
  --- @param y number Top y.<br/>
  function ttg.logo(x, y)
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
