local M = {}

-- Only these buffer-local maps replace native navigation. Native grn/gra and
-- diagnostic motions remain untouched; grr/gri/grt keep their native operations.
local navigation = {
  { "gd", "textDocument/definition", "lsp_definitions", "Definition" },
  { "gD", "textDocument/declaration", "lsp_declarations", "Declaration" },
  { "grr", "textDocument/references", "lsp_references", "References" },
  { "gri", "textDocument/implementation", "lsp_implementations", "Implementation" },
  { "grt", "textDocument/typeDefinition", "lsp_type_definitions", "Type definition" },
}

local function update_maps(buf, detached)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  for _, map in ipairs(navigation) do
    local supported = false
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf, method = map[2] })) do
      if client.id ~= detached then
        supported = true
        break
      end
    end
    local desc = "LSP: " .. map[4]
    local current = vim.api.nvim_buf_call(buf, function()
      return vim.fn.maparg(map[1], "n", false, true)
    end)
    if supported and (not current.buffer or current.buffer == 0 or current.desc == desc) then
      vim.keymap.set("n", map[1], function()
        require("snacks").picker[map[3]]()
      end, { buffer = buf, desc = desc })
    elseif not supported and current.buffer == 1 and current.desc == desc then
      vim.keymap.del("n", map[1], { buffer = buf })
    end
  end
end

-- Call during init, before native exrc. Language defaults belong here, never in
-- deferred plugin configuration. Typing adds completion capabilities before exrc.
function M.setup()
  local Nix = require("mvim.utils.nix")
  if not Nix.enabled("codeServices") then
    return
  end
  vim.lsp.config("*", {
    capabilities = {
      textDocument = { completion = { completionItem = { snippetSupport = false } } },
    },
  })

  for _, language in ipairs({
    "nix", "lua", "python", "rust", "cpp", "cmake", "haskell",
    "shell", "yaml", "json",
  }) do
    if Nix.enabled("languages", language) then
      require("mvim.languages." .. language).setup()
    end
  end

  local group = vim.api.nvim_create_augroup("mvim-lsp", { clear = true })
  vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
    group = group,
    callback = function(args)
      update_maps(args.buf, args.event == "LspDetach" and args.data.client_id or nil)
    end,
  })

  vim.keymap.set("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename symbol" })
  vim.keymap.set({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
  -- Neovim owns capability-local K and its native grn/gra mappings.
  vim.keymap.set("i", "<C-p>", vim.lsp.buf.signature_help, { desc = "Signature help" })
  vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Diagnostic details" })
  vim.keymap.set("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Quickfix list" })
  vim.keymap.set("n", "<leader>xl", "<cmd>lopen<cr>", { desc = "Location list" })
end

return M
