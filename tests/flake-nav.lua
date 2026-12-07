-- Packaged-editor integration test. No production module/source injection.
-- MVIM_NIXD_FIXTURE points at the read-only dotfiles fixture.
if vim.v.vim_did_enter == 0 then
	local script = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p")
	vim.api.nvim_create_autocmd("VimEnter", {
		once = true,
		callback = function()
			vim.schedule(function()
				local ok, err = xpcall(function()
					dofile(script)
				end, debug.traceback)
				if not ok then
					print(err)
					vim.cmd.cquit()
				end
			end)
		end,
	})
	return
end

local root = assert(vim.env.MVIM_NIXD_FIXTURE)
local results, count = {}, 0
local function check(value, message)
	assert(value, message)
	count = count + 1
	print("PASS: " .. message)
end
local function open(path)
	vim.cmd("edit! " .. vim.fn.fnameescape(path))
	local buf = vim.api.nvim_get_current_buf()
	check(
		vim.wait(30000, function()
			return #vim.lsp.get_clients({ bufnr = buf, name = "flake-nav" }) == 1
		end, 50),
		"flake-nav attaches: " .. path
	)
	return buf, vim.lsp.get_clients({ bufnr = buf, name = "flake-nav" })[1]
end
local function position(buf, needle, offset)
	for row, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
		local col = line:find(needle, 1, true)
		if col then
			return { line = row - 1, character = col - 1 + (offset or 0) }
		end
	end
	error("not found: " .. needle)
end
local function request(client, buf, method, pos)
	local reply = client:request_sync(method, {
		textDocument = { uri = vim.uri_from_bufnr(buf) },
		position = pos,
		context = method == "textDocument/references" and { includeDeclaration = false } or nil,
	}, 60000, buf)
	assert(reply and not reply.err, vim.inspect(reply))
	return reply.result
end
local function locations(result)
	if result == nil or result == vim.NIL then
		return {}
	end
	return vim.islist(result) and result or { result }
end
local function has_path(result, path)
	for _, loc in ipairs(locations(result)) do
		if vim.uri_to_fname(loc.uri or loc.targetUri) == path then
			return true
		end
	end
	return false
end

-- Explicit settings for this fixture's Nova/Maroun option tree. Production nixd
-- keeps its ordinary defaults; no host discovery or trust bypass is involved.
require("lazy").load({ plugins = { "nvim-lspconfig" } })
assert(vim.wait(1000, function()
	local config = vim.lsp.config.nixd
	return config and config.settings and config.settings.nixd
		and config.settings.nixd.formatting ~= nil
end), "base nixd configuration loaded")
local flake = "(builtins.getFlake " .. vim.json.encode(root):gsub("%${", "\\${") .. ")"
local host = flake .. ".nixosConfigurations.nova"
vim.lsp.config("nixd", {
	settings = {
		nixd = {
			nixpkgs = { expr = host .. ".pkgs" },
			options = {
				["home-manager"] = {
					expr = "let host = " .. host .. "; in "
						.. '(host.pkgs.lib.modules.mapAttrsOfSubmodule (_: { opt, ... }: opt) host.options.home-manager.users)."maroun"',
				},
			},
		},
	},
})
vim.cmd.cd(root .. "/outputs/nova")
local buf, nav = open(root .. "/outputs/nova/nova-home.nix")
local plugin = require("lazy.core.config").plugins["flake-nav-nvim"]
check(plugin and plugin.dir:match("^/nix/store/"), "Lazy uses Nix-packaged patched plugin, not a download")
check(nav.config.root_dir == root, "nearest flake, not nested startup cwd")
check(require("flake-nav").config.diagnostics.unused == false, "published modules not marked unused")
local pos = position(buf, "home.mango-apps", #"home.")
local defs = request(nav, buf, "textDocument/definition", pos)
results.moduleDefinition = defs
check(has_path(defs, root .. "/aspects/desktops/mango/default.nix"), "home.mango-apps definition")
local refs = request(nav, buf, "textDocument/references", pos)
results.moduleReferences = refs
check(has_path(refs, root .. "/outputs/nova/nova-home.nix"), "direct output consumer")
check(has_path(refs, root .. "/profiles/desktops/desktop-mango.nix"), "inherited homeManager profile consumer")
check(#refs == 2, "exactly the two direct consumers (no synthetic tests)")
check(request(nav, buf, "textDocument/hover", pos).contents.value:find("mango%-apps"), "module source hover")
local completion = request(nav, buf, "textDocument/completion", position(buf, "home.mango-apps", #"home."))
local found = false
for _, item in ipairs(completion and completion.items or {}) do
	found = found or item.label == "mango-apps"
end
check(found, "registry module completion")

-- Invoke the actual installed mappings, not just direct client requests.
check(
	vim.wait(30000, function()
		return #vim.lsp.get_clients({ bufnr = buf, name = "nixd" }) == 1
	end, 50),
	"both servers attached for navigation mappings"
)
local original_requests, seen, completed = {}, {}, {}
for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
	original_requests[client.id] = client.request
	client.request = function(self, method, params, handler, buffer)
		seen[self.name .. ":" .. method] = true
		if type(handler) == "function" then
			local inner = handler
			handler = function(...)
				completed[self.name .. ":" .. method] = true
				return inner(...)
			end
		end
		return original_requests[self.id](self, method, params, handler, buffer)
	end
end
local win = vim.api.nvim_get_current_win()
local function restore_cursor()
	vim.api.nvim_set_current_win(win)
	vim.api.nvim_win_set_buf(win, buf)
	vim.api.nvim_win_set_cursor(win, { pos.line + 1, pos.character })
end
local select = vim.ui.select
vim.ui.select = function(items, _, choose)
	choose(items[1], 1)
end
for _, key in ipairs({
	{ "gd", "textDocument/definition" },
	{ "gr", "textDocument/references" },
	{ "K", "textDocument/hover" },
}) do
	restore_cursor()
	seen, completed = {}, {}
	local mapping = vim.fn.maparg(key[1], "n", false, true)
	check(type(mapping.callback) == "function", "installed mapping " .. key[1])
	mapping.callback()
	check(
		vim.wait(30000, function()
			return completed["flake-nav:" .. key[2]] and completed["nixd:" .. key[2]]
		end, 50),
		key[1] .. " queries both flake-nav and nixd"
	)
end
vim.ui.select = select

-- Run fzf-lua's actual LSP provider/formatting, replacing only its terminal UI.
require("lazy").load({ plugins = { "fzf-lua" } })
local core = require("fzf-lua.core")
local execute = core.fzf_exec
local entries, delivered
core.fzf_exec = function(contents)
	entries = {}
	if type(contents) == "function" then
		contents(function(line, resume)
			if line then
				entries[#entries + 1] = line
			else
				delivered = true
			end
			if resume then
				vim.schedule(resume)
			end
		end)
	else
		entries, delivered = contents or {}, true
	end
end
for _, action in ipairs({ "lsp_definitions", "lsp_references" }) do
	restore_cursor()
	seen, completed, delivered = {}, {}, false
	require("fzf-lua")[action]({
		async = false,
		async_or_timeout = 30000,
		jump1 = false,
		includeDeclaration = false,
		ignore_current_line = false,
	})
	check(
		vim.wait(30000, function()
			return delivered
		end, 50),
		"fzf-lua receives " .. action
	)
	local method = action == "lsp_definitions" and "textDocument/definition" or "textDocument/references"
	check(seen["flake-nav:" .. method] and seen["nixd:" .. method], "fzf-lua queries both servers: " .. action)
	results[action] = entries
	check(#entries == (action == "lsp_definitions" and 1 or 2), "no duplicate/noise in fzf-lua " .. action)
	require("fzf-lua.utils").clear_CTX()
end
core.fzf_exec = execute
for id, original in pairs(original_requests) do
	local client = vim.lsp.get_client_by_id(id)
	if client then
		client.request = original
	end
end
restore_cursor()

-- Boundary tests for the nixd compatibility filter: only a known, empty
-- registry-reference failure may be suppressed, never useful results/errors.
local function filtered_ref(at, err, answer, name)
	local response
	local fake = {
		name = name or "nixd",
		request = function(_, _, _, callback)
			callback(err, answer)
			return true, 1
		end,
	}
	require("flake-nav.filter").wrap(fake)
	fake:request("textDocument/references", {
		textDocument = { uri = vim.uri_from_bufnr(buf) },
		position = at,
	}, function(error, result)
		response = { error = error, result = result }
	end, buf)
	return response
end
local no_variable = { code = -32001, message = "references: cannot find variable on given node" }
local filtered = filtered_ref(pos, no_variable)
check(filtered.error == nil and #filtered.result == 0, "expected nixd registry reference failure is quiet")
check(
	filtered_ref({ line = 0, character = 0 }, no_variable).error == no_variable,
	"same failure outside a resolved registry location is preserved"
)
local other_error = { code = -32001, message = "a real server failure" }
check(filtered_ref(pos, other_error).error == other_error, "other nixd failures are preserved")
check(vim.deep_equal(filtered_ref(pos, no_variable, defs).result, defs), "useful nixd reference results are preserved")
check(
	filtered_ref(pos, no_variable, nil, "another-server").error == no_variable,
	"other language servers' errors are preserved"
)

-- Exercise the narrow inherited-class patch, including lexical shadowing.
local parse = require("flake-nav.parse")
local function keys(text)
	local out = {}
	for _, use in ipairs(parse.parse(text).uses) do
		out[#out + 1] = use.class .. "." .. use.name
	end
	table.sort(out)
	return table.concat(out, ",")
end
check(
	keys("let inherit (config.flake.modules) nixos homeManager; in [ nixos.mango homeManager.mango-apps ]")
		== "homeManager.mango-apps,nixos.mango",
	"both inherited classes resolve"
)
check(
	keys("let inherit (fm) nixos; fm = config.flake.modules; in nixos.mango") == "nixos.mango",
	"inherited alias fixed point"
)
check(
	keys("let inherit (config.flake.modules) nixos; in let inherit (other) nixos; in nixos.mango") == "",
	"unrelated inherited binding shadows alias"
)
check(
	keys("let inherit (config.flake.modules) nixos; in nixos: nixos.mango") == "",
	"function argument shadows inherited alias"
)
check(keys("let inherit (pkgs) nixos; in nixos.mango") == "", "unrelated inherit is not a registry")

buf, nav = open(root .. "/profiles/desktops/desktop-mango.nix")
defs = request(nav, buf, "textDocument/definition", position(buf, "nixos.mango", #"nixos."))
check(has_path(defs, root .. "/aspects/desktops/mango/default.nix"), "inherited NixOS alias definition")
buf, nav = open(root .. "/aspects/desktops/mango/default.nix")
local mango_path_pos = position(buf, "./mango-home.nix", 3)
check(
	vim.wait(30000, function()
		return #vim.lsp.get_clients({ bufnr = buf, name = "nixd" }) == 1
	end, 50),
	"nixd alongside in-process server"
)
local nixd = vim.lsp.get_clients({ bufnr = buf, name = "nixd" })[1]
local path_defs = request(nixd, buf, "textDocument/definition", mango_path_pos)
check(has_path(path_defs, root .. "/aspects/desktops/mango/mango-home.nix"), "nixd follows the module's path import")
results.pathDefinition = path_defs

-- Plain downstream HM: retain nixd's schema even though static option class
-- inference cannot identify arbitrary path-imported files as Home Manager.
buf, nav = open(root .. "/aspects/desktops/hyprland/hyprland-apps.nix")
pos = position(buf, "custom.desktop.logoutCommand", #"custom.desktop.")
local hover
check(
	vim.wait(60000, function()
		hover = request(nixd, buf, "textDocument/hover", pos)
		return hover and hover.contents ~= nil
	end, 250),
	"nixd hover in plain downstream HM file"
)
results.downstreamNixdHover = hover
results.downstreamNavDefinition = request(nav, buf, "textDocument/definition", pos) or vim.NIL
local filter = require("flake-nav.filter")
filter.remap = false
local raw_defs = request(nixd, buf, "textDocument/definition", pos)
results.rawStoreDefinition = raw_defs
local function in_store(result)
	for _, loc in ipairs(locations(result)) do
		if vim.uri_to_fname(loc.uri or loc.targetUri):match("^/nix/store/") then
			return true
		end
	end
	return false
end
check(in_store(raw_defs), "actual nixd initially returns a Nix store declaration")
filter.remap = true
defs = request(nixd, buf, "textDocument/definition", pos)
results.remappedDefinition = defs
-- If flake-nav also knows the option, its duplicate filter may own the jump.
local all_defs = vim.lsp.buf_request_sync(buf, "textDocument/definition", {
	textDocument = { uri = vim.uri_from_bufnr(buf) },
	position = pos,
}, 60000)
local mapped = false
for _, reply in pairs(all_defs) do
	mapped = mapped or has_path(reply.result, root .. "/aspects/desktop-apps/wlogout/default.nix")
end
check(mapped, "store-backed nixd declaration remapped to this working tree")
vim.api.nvim_buf_set_lines(buf, 0, -1, false, { '{ ... }: { home.stateVersion = "26.11"; }' })
vim.wait(200)
local external = request(nixd, buf, "textDocument/definition", position(buf, "stateVersion"))
results.externalDefinition = external
check(in_store(external), "unrelated Home Manager input declaration stays in Nix store")

-- Independent sibling worktrees, multiple contributions, unsaved edits.
local sandbox = "/tmp/opencode/flake-nav-" .. vim.uv.hrtime()
local function write(path, lines)
	vim.fn.mkdir(vim.fs.dirname(path), "p")
	vim.fn.writefile(lines, path)
end
for _, name in ipairs({ "a", "b" }) do
	local dir = sandbox .. "/" .. name
	write(dir .. "/flake.nix", { "{ outputs = _: {}; }" })
	write(dir .. "/definition.nix", { "{ flake.modules.homeManager.shared = {}; }" })
	write(
		dir .. "/consumer.nix",
		{ "let inherit (config.flake.modules) homeManager; in { imports = [ homeManager.shared ]; }" }
	)
end
write(sandbox .. "/a/second.nix", { '{ flake.modules.homeManager.shared.config.home.username = "a"; }' })
write(sandbox .. "/a/tests/fake.nix", { "{ flake.modules.homeManager.shared = {}; }" })
local a_buf, a = open(sandbox .. "/a/consumer.nix")
local a_pos = position(a_buf, "homeManager.shared", #"homeManager.")
defs = request(a, a_buf, "textDocument/definition", a_pos)
check(#defs == 2, "all contributions, excluding tests")
check(
	has_path(defs, sandbox .. "/a/definition.nix") and has_path(defs, sandbox .. "/a/second.nix"),
	"multiple-contribution source locations"
)
local b_buf, b = open(sandbox .. "/b/consumer.nix")
check(a.id ~= b.id, "different worktree uses a different in-process LSP")
defs = request(b, b_buf, "textDocument/definition", position(b_buf, "homeManager.shared", #"homeManager."))
check(#defs == 1 and has_path(defs, sandbox .. "/b/definition.nix"), "no cross-worktree definitions")
local edit_buf = open(sandbox .. "/b/definition.nix")
vim.api.nvim_buf_set_lines(edit_buf, 0, -1, false, { "{ flake.modules.homeManager.unsaved = {}; }" })
vim.wait(200)
defs = request(b, b_buf, "textDocument/definition", position(b_buf, "homeManager.shared", #"homeManager."))
check(#defs == 0, "unsaved definition removal observed")
vim.api.nvim_buf_set_lines(
	b_buf,
	0,
	-1,
	false,
	{ "let inherit (config.flake.modules) homeManager; in { imports = [ homeManager.unsaved ]; }" }
)
vim.wait(200)
defs = request(b, b_buf, "textDocument/definition", position(b_buf, "homeManager.unsaved", #"homeManager."))
check(has_path(defs, sandbox .. "/b/definition.nix"), "unsaved consumer and definition resolve")
check(vim.fn.readfile(sandbox .. "/b/definition.nix")[1]:find("shared", 1, true), "unsaved edits never written")

vim.fn.writefile({ vim.json.encode(results) }, vim.env.FLAKE_NAV_RESULTS or "/tmp/opencode/flake-nav-results.json")
print("PASS: " .. count .. " flake-nav assertions")
vim.cmd("qa!")
