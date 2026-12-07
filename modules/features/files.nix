{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.files.enable = lib.mkEnableOption "file management and search workflows" // {
    default = true;
  };

  config = lib.mkIf config.features.files.enable {
    specs = {
      snacks-nvim = {
        data = mvimPkgs.vimPlugins.snacks-nvim;
        lazy = true;
      };
      yazi-nvim = {
        data = mvimPkgs.vimPlugins.yazi-nvim;
        lazy = true;
      };
      plenary-nvim = {
        data = mvimPkgs.vimPlugins.plenary-nvim;
        lazy = true;
      };
    };
    runtimePkgs = with mvimPkgs; [
      git
      ripgrep
      fd
      yazi
    ];
  };
}
