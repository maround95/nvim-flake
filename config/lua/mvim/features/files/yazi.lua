local M = {}
-- One retained session; selections are single-flight. q hides, Q exits.
-- The pinned patch supplies reusable windows, selection dispatch and DDS hooks.
local session

local function alive()
  return session and vim.api.nvim_buf_is_valid(session.buffer)
    and vim.fn.jobwait({ session.job }, 0)[1] == -1
end

local function target_window(context)
  if vim.api.nvim_win_is_valid(context.prev_win) then return context.prev_win end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative == "" then return win end
  end
end

local function hide()
  if not alive() then return end
  local context = session.context
  vim.cmd.stopinsert()
  local target = target_window(context)
  if target then vim.api.nvim_set_current_win(target) end
  context.window:hide()
  context.ya_process:set_visible(false)
end

local function show()
  local context = session.context
  context.prev_win = vim.api.nvim_get_current_win()
  context.window:open_and_display()
  context.ya_process:set_visible(true)
  vim.cmd.startinsert()
end

-- Overlay, rather than replace, the user's Yazi config. Only the companion
-- plugin and its initialization are owned here; nothing in ~/.config is edited.
local function config_home(plugin, base)
  base = base or vim.env.YAZI_CONFIG_HOME
    or (vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config")) .. "/yazi"
  local home = vim.fn.tempname()
  vim.fn.mkdir(home .. "/plugins", "p")
  local function link_entries(from, to, skip)
    if vim.fn.isdirectory(from) ~= 1 then return end
    for name in vim.fs.dir(from) do
      if not skip[name] then
        assert(vim.uv.fs_symlink(from .. "/" .. name, to .. "/" .. name))
      end
    end
  end
  link_entries(base, home, { plugins = true, ["init.lua"] = true })
  link_entries(base .. "/plugins", home .. "/plugins", { ["nvim.yazi"] = true })
  assert(vim.uv.fs_symlink(plugin .. "/yazi-plugin/nvim.yazi", home .. "/plugins/nvim.yazi"))
  local init = vim.fn.filereadable(base .. "/init.lua") == 1
    and table.concat(vim.fn.readfile(base .. "/init.lua"), "\n") or ""
  local script = "(function()\n" .. init .. '\nend)()\nrequire("nvim"):setup()\n'
  vim.fn.writefile(vim.split(script, "\n", { plain = true }), home .. "/init.lua")
  vim.api.nvim_create_autocmd("VimLeavePre", {
    once = true,
    callback = function()
      if alive() then
        local current = session
        vim.fn.jobstop(current.job)
        current.context.ya_process:kill_and_wait(1000)
      end
      vim.fn.delete(home, "rf")
    end,
  })
  return home
end

local function before_open(_, input_path, args)
  if not alive() then
    session = nil
    return false
  end
  local context = session.context
  local visible = vim.api.nvim_win_is_valid(context.window.win)
  if args and args.resume and visible then
    hide()
    return true
  end
  -- Resume never reveals a path: doing so would discard search/filter context.
  if not (args and args.resume) then
    local path = require("yazi.utils").selected_file_paths(input_path)[1].filename
    local is_directory = vim.fn.isdirectory(path) == 1
    if args and args.new_tab then
      context.api:emit_to_yazi({ "tab_create", "--str", is_directory and path or vim.fs.dirname(path) })
      if not is_directory then context.api:reveal(path) end
    elseif is_directory then
      context.api:emit_to_yazi({ "cd", "--str", path })
    else
      context.api:reveal(path)
    end
  end
  if not visible then show() end
  return true
end

local function request_selection(config, callbacks)
  if not alive() or session.config ~= config then return false end
  if session.pending then return true end
  if not session.context.ya_process:is_ready() then
    vim.notify("Yazi is still connecting; try again", vim.log.levels.INFO)
    return true
  end
  session.pending = callbacks
  callbacks.api:emit_to_yazi({ "plugin", "nvim", "mvim_select" })
  return true
end

local function plugin_event(payload, config, context)
  if not vim.tbl_contains({ "mvim_open", "mvim_open_selected", "mvim_select", "mvim_hide" }, payload.action) then
    return false
  end
  -- Require our exact sender, including for custom events on the shared DDS bus.
  if not alive() or session.context ~= context or payload.yazi_id ~= context.ya_process.yazi_id then
    return true
  end
  if payload.action == "mvim_hide" then
    hide()
    return true
  end
  local callbacks
  if payload.action == "mvim_select" then
    callbacks = session.pending
    session.pending = nil
    if not callbacks then return true end
  elseif session.pending then
    return true
  end
  -- Consume replies even while hidden, but never execute their action there.
  if not vim.api.nvim_win_is_valid(context.window.win) then return true end
  local files = payload.selected or {}
  if #files == 0 and payload.hovered then files = { payload.hovered } end
  if #files == 0 then return true end
  if payload.action == "mvim_open" and #(payload.selected or {}) == 0
    and vim.fn.isdirectory(files[1]) == 1
  then
    context.api:emit_to_yazi({ "enter" })
    return true
  end

  -- Match upstream's per-action callbacks without mutating the session's defaults.
  local action_config = vim.tbl_extend("force", {}, config)
  action_config.hooks = vim.tbl_extend("force", {}, config.hooks)
  if callbacks then
    action_config.open_file_function = callbacks.on_file_opened
    action_config.hooks.yazi_opened_multiple_files = callbacks.on_multiple_files_opened
  end
  local cwd = context.ya_process.cwd or vim.fn.getcwd()
  hide()
  local target = target_window(context)
  if target then
    require("yazi.utils").open_selected_files(target, action_config, files, {
      last_directory = require("plenary.path"):new(cwd),
    })
  end
  return true
end

-- Integration-owned hooks consume handled operations first. User hooks receive
-- unhandled operations; yazi_opened always runs after the session is registered.
local function fallback(handler, previous)
  return function(...)
    if handler(...) then return true end
    if previous then return previous(...) end
    return false
  end
end

local function on_exit(context, _, files)
  if not session or session.context ~= context then return true end
  local hidden = not vim.api.nvim_win_is_valid(context.window.win)
  session = nil
  -- A background exit must not steal focus or run selection callbacks.
  return hidden and #files == 0
end

function M.setup(opts)
  local plugin = require("mvim.utils.nix").path("yazi.nvim")
  opts.config_home = config_home(plugin, opts.config_home)
  local hooks = opts.hooks or {}
  opts.hooks = vim.tbl_extend("force", {}, hooks, {
    before_open = fallback(before_open, hooks.before_open),
    on_selection_requested = fallback(request_selection, hooks.on_selection_requested),
    on_plugin_event = fallback(plugin_event, hooks.on_plugin_event),
    yazi_opened = function(path, buffer, config, context)
      session = {
        buffer = buffer, config = config, context = context,
        job = vim.b[buffer].terminal_job_id,
      }
      -- Prevent horizontal scrolling before terminal mode resumes on reopen.
      vim.api.nvim_create_autocmd("BufWinEnter", {
        buffer = buffer,
        callback = function() vim.wo.sidescrolloff = 0 end,
      })
      if hooks.yazi_opened then hooks.yazi_opened(path, buffer, config, context) end
    end,
    on_yazi_exited = fallback(on_exit, hooks.on_yazi_exited),
  })
  require("yazi").setup(opts)
end

return M
