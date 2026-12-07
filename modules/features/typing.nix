{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.typing.enable = lib.mkEnableOption "completion and paired typing" // {
    default = true;
  };

  config = lib.mkIf config.features.typing.enable {
    specs = {
      blink-cmp = {
        data = mvimPkgs.vimPlugins.blink-cmp;
        lazy = true;
      };
      colorful-menu-nvim = {
        data = mvimPkgs.vimPlugins.colorful-menu-nvim;
        lazy = true;
      };
      mini-keymap = {
        data = mvimPkgs.vimPlugins.mini-keymap;
        lazy = true;
      };
      nvim-autopairs = {
        data = mvimPkgs.vimPlugins.nvim-autopairs;
        lazy = true;
      };
    };
  };
}
