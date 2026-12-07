{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.cmake.enable =
    lib.mkEnableOption "CMake/Ninja intelligence and explicit build actions"
    // {
      default = true;
    };

  config = lib.mkIf (config.features.codeServices.enable && config.features.languages.cmake.enable) {
    treesitter.parsers = [
      "cmake"
      "ninja"
    ];
    specs.cmake-tools-nvim = {
      data = mvimPkgs.vimPlugins.cmake-tools-nvim;
      lazy = true;
    };
    runtimePkgs = with mvimPkgs; [
      neocmakelsp
      cmake
      ninja
      cmake-format
    ];
  };
}
