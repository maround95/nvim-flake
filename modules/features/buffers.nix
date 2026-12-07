{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.buffers.enable = lib.mkEnableOption "ordered buffers and worktree file pins" // {
    default = true;
  };

  config = lib.mkIf config.features.buffers.enable {
    specs = {
      nvim-cokeline = {
        data = mvimPkgs.vimPlugins.nvim-cokeline;
        lazy = true;
      };
      harpoon2 = {
        data = mvimPkgs.vimPlugins.harpoon2;
        lazy = true;
      };
      plenary-nvim = {
        data = mvimPkgs.vimPlugins.plenary-nvim;
        lazy = true;
      };
      snacks-nvim = {
        data = mvimPkgs.vimPlugins.snacks-nvim;
        lazy = true;
      };
    };
  };
}
