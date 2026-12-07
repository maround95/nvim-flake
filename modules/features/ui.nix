{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.ui.enable = lib.mkEnableOption "the editor UI and notification stack" // {
    default = true;
  };

  config = lib.mkIf config.features.ui.enable {
    specs = {
      snacks-nvim = {
        data = mvimPkgs.vimPlugins.snacks-nvim;
        lazy = true;
      };
      noice-nvim = {
        data = mvimPkgs.vimPlugins.noice-nvim;
        lazy = true;
      };
      nui-nvim = {
        data = mvimPkgs.vimPlugins.nui-nvim;
        lazy = true;
      };
      lualine-nvim = {
        data = mvimPkgs.vimPlugins.lualine-nvim;
        lazy = true;
      };
      which-key-nvim = {
        data = mvimPkgs.vimPlugins.which-key-nvim;
        lazy = true;
      };
    };
  };
}
