local M = {}

-- Ordinary Snacks sources; Snacks owns resume state and selection.
function M.opts(_, opts)
  opts.picker = opts.picker or {}
  opts.picker.enabled = true
  opts.picker.sources = opts.picker.sources or {}
  local sources = opts.picker.sources
  local defaults = require("snacks").picker.sources
  local function source(name, base, cwd, extra)
    sources[name] = vim.tbl_deep_extend("force", vim.deepcopy(defaults[base]), extra or {})
    local opened = false
    local function fresh(seed)
      local scope = cwd == "worktree" and require("mvim.utils.root").get() or vim.fn.getcwd()
      local initial = vim.tbl_deep_extend("force", {}, sources[name], {
        source = name, cwd = scope, pattern = "", search = "",
      })
      if name == "worktree_files" then
        initial.finder = vim.fs.root(scope, ".git") and "git_files" or "files"
      end
      if seed and base == "grep_word" then
        local visual = Snacks.picker.util.visual()
        initial.search = visual and visual.text or vim.fn.expand("<cword>")
      end
      initial.actions = vim.tbl_extend("force", initial.actions or {}, {
        fresh = function(picker)
          picker:close()
          vim.schedule(fresh)
        end,
      })
      initial.win = vim.tbl_deep_extend("force", initial.win or {}, {
        input = { keys = {
          ["<c-f>"] = { "fresh", mode = { "n", "i" } },
        } },
      })
      return Snacks.picker.pick(initial)
    end
    -- Only initialization is tracked here.
    return function()
      local active = Snacks.picker.get({ source = name })[1]
      if active then return active:close() end
      if opened then return Snacks.picker.resume(name) end
      opened = true
      return fresh(true)
    end
  end
  M.files = source("worktree_files", "git_files", "worktree", { untracked = true })
  M.cwd_files = source("cwd_files", "files", "cwd", { hidden = true, ignored = true })
  M.grep = source("worktree_grep", "grep", "worktree")
  M.cwd_grep = source("cwd_grep", "grep", "cwd")
  M.word = source("worktree_word", "grep_word", "worktree")
  M.cwd_word = source("cwd_word", "grep_word", "cwd")
end

return M
