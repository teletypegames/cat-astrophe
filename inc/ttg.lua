--- TTG: the Teletype Games logo, the boot splash and the credits screen (the same file in every TTG TIC-80 game).
--- @section ttg
ttg = {}

do
  -- the logo is 17x13 background tiles from TILE0, row by row; laid once into map RAM at MX, MY
  local TILE0, MX, MY, TW, TH = 16, 30, 0, 17, 13
  local laid = false

  --- Draws the TTG pixel logo (136x104) with its top-left corner at x, y.
  --- @within ttg
  --- @param x number Left x.<br/>
  --- @param y number Top y.<br/>
  function ttg.logo(x, y)
    if not laid then
      for r = 0, TH - 1 do
        for c = 0, TW - 1 do mset(MX + c, MY + r, TILE0 + r * TW + c) end
      end
      laid = true
    end
    map(MX, MY, TW, TH, x, y)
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
