if not require("mvim.utils.nix").enabled("structure") then return end

-- Only remove the native local maps which shadow our Tree-sitter motions.
for _, mode in ipairs({ "n", "x", "o" }) do
  for _, key in ipairs({ "]m", "[m", "]M", "[M" }) do
    if vim.fn.maparg(key, mode, false, true).buffer == 1 then
      vim.keymap.del(mode, key, { buffer = true })
    end
  end
end
