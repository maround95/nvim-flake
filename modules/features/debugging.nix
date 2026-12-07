{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.debugging.enable =
    lib.mkEnableOption "DAP, virtual text and explicitly opened debug views"
    // {
      default = true;
    };

  config = lib.mkIf config.features.debugging.enable {
    specs = {
      nvim-dap = {
        data = mvimPkgs.vimPlugins.nvim-dap;
        lazy = true;
      };
      nvim-dap-view = {
        data = mvimPkgs.vimPlugins.nvim-dap-view;
        lazy = true;
      };
      nvim-dap-virtual-text = {
        data = mvimPkgs.vimPlugins.nvim-dap-virtual-text;
        lazy = true;
      };
    };
  };
}
