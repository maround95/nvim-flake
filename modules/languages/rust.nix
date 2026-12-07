{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.rust.enable =
    lib.mkEnableOption "Rust/RON intelligence and manual formatting"
    // {
      default = true;
    };

  config = lib.mkIf (config.features.codeServices.enable && config.features.languages.rust.enable) {
    treesitter.parsers = [
      "rust"
      "ron"
    ];
    specs = {
      rustaceanvim = {
        data = mvimPkgs.vimPlugins.rustaceanvim;
        lazy = true;
      };
      crates-nvim = {
        data = mvimPkgs.vimPlugins.crates-nvim;
        lazy = true;
      };
    };
    runtimePkgs = with mvimPkgs; [
      rust-analyzer
      rustfmt
    ];
    info.debugging.native.lldb = lib.mkIf config.features.debugging.enable "${mvimPkgs.lldb}/bin/lldb-dap";
  };
}
