{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.gitReview.enable = lib.mkEnableOption "Neogit, CodeDiff and Diffview-plus" // {
    default = true;
  };

  config = lib.mkIf config.features.gitReview.enable {
    runtimePkgs = [ mvimPkgs.git ];
    env = {
      VSCODE_DIFF_NO_AUTO_INSTALL = "1";
      CODEDIFF_WATCHER_NO_AUTO_INSTALL = "1";
    };
    specs = {
      neogit = {
        data = mvimPkgs.vimPlugins.neogit;
        lazy = true;
      };
      codediff-nvim = {
        data = mvimPkgs.vimPlugins.codediff-nvim;
        lazy = true;
      };
      diffview-plus-nvim = {
        data = mvimPkgs.vimPlugins.diffview-plus-nvim;
        lazy = true;
      };
      nui-nvim = {
        data = mvimPkgs.vimPlugins.nui-nvim;
        lazy = true;
      };
      plenary-nvim = {
        data = mvimPkgs.vimPlugins.plenary-nvim;
        lazy = true;
      };
    };
  };
}
