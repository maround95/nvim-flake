local M = {}
local state, breakpoint_count = "", 0

function M.refresh_breakpoints()
  breakpoint_count = 0
  for _, points in pairs(require("dap.breakpoints").get()) do
    breakpoint_count = breakpoint_count + #points
  end
end

function M.breakpoint()
  require("dap").toggle_breakpoint()
  M.refresh_breakpoints()
end

function M.conditional_breakpoint()
  vim.ui.input({ prompt = "Breakpoint condition: " }, function(condition)
    if condition and condition ~= "" then
      require("dap").set_breakpoint(condition)
      M.refresh_breakpoints()
    end
  end)
end

function M.session_status()
  return state ~= "" and ("DAP:" .. state) or ""
end

function M.breakpoint_status()
  return breakpoint_count > 0 and ("BP:" .. breakpoint_count) or ""
end

function M.setup()
  local dap = require("dap")
  local states = {}
  local function update(session, value)
    states[session] = value
    state = states[dap.session()] or ""
  end
  dap.listeners.on_session["mvim-status"] = function(_, session)
    state = session and (states[session] or "starting") or ""
  end
  dap.listeners.after.event_initialized["mvim-status"] = function(session) update(session, "running") end
  dap.listeners.after.event_continued["mvim-status"] = function(session) update(session, "running") end
  dap.listeners.after.event_stopped["mvim-status"] = function(session) update(session, "stopped") end
  for _, event in ipairs({ "event_terminated", "disconnect" }) do
    dap.listeners.after[event]["mvim-status"] = function(session) update(session, nil) end
  end

  -- DAP reads .vscode/launch.json on demand through its built-in provider.
  local info = require("nix-info")
  local Nix = require("mvim.utils.nix")
  if Nix.enabled("languages", "lua") then
    require("mvim.languages.lua").debug()
  end
  if Nix.enabled("languages", "python") then
    require("mvim.languages.python").debug()
  end
  if Nix.enabled("codeServices")
    and (Nix.enabled("languages", "rust") or Nix.enabled("languages", "cpp"))
  then
    dap.adapters.lldb = {
      type = "executable",
      command = assert(info(nil, "info", "debugging", "native", "lldb")),
      name = "lldb",
    }
    if Nix.enabled("languages", "cpp") then
      local gdb = info(nil, "info", "debugging", "native", "gdb")
      if gdb then
        dap.adapters.gdb = {
          type = "executable",
          command = gdb,
          args = { "--interpreter=dap" },
        }
      end
      for _, ft in ipairs({ "c", "cpp", "cuda" }) do
        dap.configurations[ft] = dap.configurations[ft] or {}
        table.insert(dap.configurations[ft], {
          name = "Launch native executable (LLDB)",
          type = "lldb",
          request = "launch",
          program = function()
            return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
        })
      end
    end
  end
  -- Also pick up edits made through commands or dap-view when returning to code.
  vim.api.nvim_create_autocmd({ "BufEnter", "CmdlineLeave" }, {
    group = vim.api.nvim_create_augroup("mvim-debug", { clear = true }),
    callback = function() vim.schedule(M.refresh_breakpoints) end,
  })
  M.refresh_breakpoints()
end

return M
