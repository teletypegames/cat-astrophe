std = "lua53"
-- the contract's globals (inc/core.lua header): nothing else may be global
globals = {
  "TIC", "BOOT", "SCN", "BDR", "OVR", "MENU",
  "core", "paths", "stages", "player", "cats", "pickups", "hud", "room", "game", "ttg", "scenes",
  "W", "H", "KEY", "U", "D", "L", "R", "A", "B", "MARGIN", "OUT", "DEAD_T",
  "WARN_T", "TRANCE_T", "FLEE_MUL", "MOUSE_V", "PICK_V", "HIT_CAT", "HIT_PICK",
  "STAGE_AT", "OVERTIME", "RATE0", "RATE_UP", "V0", "V_UP", "GAP_MIN", "V_MAX", "MAX_CATS", "CATNIP_GAP", "SPRAY_GAP", "CATS",
  "SFX_MEOW", "SFX_PICK", "SFX_TRANCE", "SFX_SPRAY", "SFX_SQUEAK", "SFX_STAGE",
  "MUS_TITLE", "MUS_GAME",
  "SPR_MOUSE", "SPR_CHONK", "SPR_ZOOMIES", "SPR_SPARKY", "SPR_FLOOF", "SPR_SCHROD", "SPR_SCHROD_EMPTY", "SPR_BOING", "SPR_MOUSE_CLASSIC", "SPR_MOUSE_DEAD_CLASSIC", "LEAP_CROUCH", "LEAP_AIR", "SPR_MOUSE_DEAD",
  "SPR_CATNIP", "SPR_SPRAY", "SPR_CATNIP_S", "SPR_SPRAY_S", "TILE_FLOOR", "TILE_HATCH", "SPR_BANG", "SPR_SPARK", "SPR_DROP",
}
read_globals = {
  "btn", "btnp", "circ", "circb", "clip", "cls", "elli", "ellib", "exit", "fget", "font", "fset",
  "key", "keyp", "line", "map", "memcpy", "memset", "mget", "mouse", "mset", "music", "peek",
  "peek1", "peek2", "peek4", "pix", "pmem", "poke", "poke1", "poke2", "poke4", "rect", "rectb",
  "reset", "sfx", "spr", "sync", "textri", "time", "trace", "tri", "trib", "tstamp", "ttri", "vbank"
}
