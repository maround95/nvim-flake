{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.nix.enable = lib.mkEnableOption "Nix intelligence and tools" // {
    default = true;
  };

  config = lib.mkIf (config.features.codeServices.enable && config.features.languages.nix.enable) {
    treesitter.parsers = [ "nix" ];
    specs.flake-nav-nvim = {
      data = mvimPkgs.vimPlugins.flake-nav-nvim;
      lazy = true;
    };
    runtimePkgs = with mvimPkgs; [
      nixd
      nixfmt
      deadnix
      statix
    ];
  };
}
