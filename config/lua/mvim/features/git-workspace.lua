local Nix = require("mvim.utils.nix")
if not Nix.enabled("gitWorkspace") then return {} end

local function lazygit(args)
  return Snacks.lazygit.open({
    cwd = require("mvim.utils.root").get(), count = 1, args = args,
  })
end

local function attach(buf)
  if vim.bo[buf].buftype ~= "" then return false end
  local gs = require("gitsigns")
  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
  end
  local function range(action)
    return function()
      local first, last = vim.fn.line("."), vim.fn.line("v")
      action({ math.min(first, last), math.max(first, last) })
    end
  end
  -- Do not shadow review-local navigation. Native diff panes describe their
  -- displayed comparison, rather than Gitsigns' working-file/index changes.
  for key, direction in pairs({ ["]c"] = "next", ["[c"] = "prev" }) do
    local local_map = vim.api.nvim_buf_call(buf, function() return vim.fn.maparg(key, "n", false, true) end)
    if local_map.buffer ~= 1 then
      map("n", key, function()
        if vim.wo.diff then
          vim.cmd.normal({ (vim.v.count > 0 and tostring(vim.v.count) or "") .. key, bang = true })
        else
          gs.nav_hunk(direction, { count = vim.v.count1 })
        end
      end, direction == "next" and "Next change" or "Previous change")
    end
  end
  map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
  map("x", "<leader>hs", range(gs.stage_hunk), "Stage selected lines")
  map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
  map("x", "<leader>hr", range(gs.reset_hunk), "Reset selected lines")
  map("n", "<leader>hS", gs.stage_buffer, "Stage buffer")
  map("n", "<leader>hR", function()
    if vim.fn.confirm("Reset all working-file changes?", "&Reset\n&Cancel", 2) == 1 then
      gs.reset_buffer()
    end
  end, "Reset buffer (confirm)")
  map("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
  map("n", "<leader>hb", gs.blame_line, "Blame line")
  map("n", "<leader>hB", gs.blame, "Blame buffer")
  map("n", "<leader>uG", gs.toggle_signs, "Toggle Git signs")
end

return {
  {
    name = "snacks.nvim", dir = Nix.path("snacks.nvim"), build = false,
    lazy = false,
    opts = function(_, opts)
      local executable = vim.fn.shellescape(vim.v.progpath)
      local remote = executable .. ' --server "$NVIM"'
      local hide = remote .. " --remote-send '<C-\\><C-n>q'"
      opts.lazygit = vim.tbl_deep_extend("force", opts.lazygit or {}, {
        win = {
          keys = {
            hide = { "<C-c>", "hide", mode = "t" },
          },
        },
        config = { os = {
          editPreset = "nvim-remote",
          -- LazyGit shell-escapes filename/dir template values. RPC opens only
          -- after hiding the originating terminal; no process is terminated.
          edit = hide .. " && " .. remote .. " --remote {{filename}}",
          editAtLine = hide .. " && " .. remote .. " --remote {{filename}} && "
            .. remote .. ' --remote-send ":{{line}}<CR>"',
          openDirInEditor = hide .. " && " .. remote .. " --remote {{dir}}",
          -- Commit-message editing must wait for an actual editor process.
          editAtLineAndWait = executable .. " +{{line}} -- {{filename}}",
          suspendOnEdit = false,
        } },
      })
    end,
    keys = {
      { "<leader>gg", function() lazygit() end, desc = "LazyGit worktree" },
      { "<leader>gl", function() lazygit({ "log" }) end, desc = "LazyGit repository log" },
      { "<leader>gL", function()
        local file = vim.api.nvim_buf_get_name(0)
        if file ~= "" then lazygit({ "-f", file }) end
      end, desc = "LazyGit file log" },
    },
  },
  {
    name = "gitsigns.nvim", dir = Nix.path("gitsigns.nvim"), build = false,
    event = { "BufReadPre", "BufNewFile" },
    opts = function(_, opts)
      local previous = opts.on_attach
      opts.on_attach = function(buf)
        if previous and previous(buf) == false then return false end
        return attach(buf)
      end
    end,
  },
}
