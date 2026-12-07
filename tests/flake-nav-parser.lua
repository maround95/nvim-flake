-- Invoke with +luafile so the packaged editor initializes Lazy.
-- Run pinned upstream parser-use cases with just its two MiniTest primitives
-- adapted to assertions, not a claim to run the full upstream test suite.
local ok, err = xpcall(function()
	require("lazy").load({ plugins = { "flake-nav-nvim" } })
	local plugin = assert(require("lazy.core.config").plugins["flake-nav-nvim"])
	assert(plugin.dir:match("^/nix/store/"), "use the packaged plugin")
	local original = _G.MiniTest
	_G.MiniTest = {
		new_set = function()
			return {}
		end,
		expect = {
			equality = function(actual, expected)
				assert(vim.deep_equal(actual, expected), vim.inspect({ actual = actual, expected = expected }))
			end,
		},
	}
	local cases = dofile(plugin.dir .. "/tests/test_parse_uses.lua")
	local count = 0
	for name, test in pairs(cases) do
		local passed, error = pcall(test)
		assert(passed, name .. ": " .. tostring(error))
		count = count + 1
	end
	_G.MiniTest = original
	assert(count == 17, "unexpected upstream cases: " .. count)
	print("PASS: " .. count .. " upstream parser-use cases against packaged patches")
end, debug.traceback)
if not ok then
	print(err)
	vim.cmd.cquit()
end
vim.cmd("qa!")
