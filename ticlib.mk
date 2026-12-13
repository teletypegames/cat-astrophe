# ticlib: included by a game's Makefile:
#   include lib/ticlib/ticlib.mk
# A TIC-80 cart is the game's .inc list concatenated: the game lists the lib's files there
# itself, relative to inc/ (../lib/ticlib/core/core.lua), so the WarpEngine pipeline builds
# it as before. TICLIB_SRCS only makes the build depend on them; TICLIB_STUB is the test stub.
TICLIB_DIR  ?= lib/ticlib
TICLIB_SRCS := $(wildcard $(TICLIB_DIR)/core/*.lua $(TICLIB_DIR)/ttg/*.lua)
TICLIB_STUB := $(TICLIB_DIR)/test/tic_stub.lua
