{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.cpp.enable =
    lib.mkEnableOption "C/C++/CUDA intelligence and manual formatting"
    // {
      default = true;
    };

  config = lib.mkIf (config.features.codeServices.enable && config.features.languages.cpp.enable) {
    treesitter.parsers = [
      "c"
      "cpp"
      "cuda"
    ];
    specs.clangd-extensions-nvim = {
      data = mvimPkgs.vimPlugins.clangd_extensions-nvim;
      lazy = true;
    };
    # Editor tools only: keep the project's C/C++ compiler and compile database.
    runtimePkgs = [ mvimPkgs.clang-tools ];
    info.debugging.native = lib.mkIf config.features.debugging.enable (
      {
        lldb = "${mvimPkgs.lldb}/bin/lldb-dap";
      }
      // lib.optionalAttrs mvimPkgs.stdenv.hostPlatform.isLinux {
        gdb = "${mvimPkgs.gdb}/bin/gdb";
      }
    );
  };
}
