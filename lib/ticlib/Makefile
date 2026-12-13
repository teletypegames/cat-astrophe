# ticlib: the self-test and the lint (CI runs the same)
check: test lint
	sh tools/check-core-ttg.sh

test:
	lua test/run.lua

lint:
	luacheck core ttg test

.PHONY: check test lint
