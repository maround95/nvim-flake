{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.gitWorkspace.enable = lib.mkEnableOption "LazyGit and working-file Git hunks" // {
    default = true;
  };

  config = lib.mkIf config.features.gitWorkspace.enable {
    specs = {
      snacks-nvim = {
        data = mvimPkgs.vimPlugins.snacks-nvim;
        lazy = true;
      };
      gitsigns-nvim = {
        data = mvimPkgs.vimPlugins.gitsigns-nvim;
        lazy = true;
      };
    };
    runtimePkgs = with mvimPkgs; [
      git
      lazygit
    ];
  };
}
