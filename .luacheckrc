-- luacheck for ticlib: the TIC-80 API is read-only, the lib's tables are its globals
std = "lua54"
max_line_length = false
globals = {"core", "ttg", "print", "btn", "btnp", "pmem", "font", "mouse", "time", "tstamp", "W", "H", "A", "B"}
read_globals = {"cls", "map", "mset", "spr", "sfx", "music", "rect", "rectb", "peek", "poke", "poke4", "trace"}
files["test/tic_stub.lua"] = {allow_defined_top = true, globals = {"_G"}, ignore = {"131"}}
