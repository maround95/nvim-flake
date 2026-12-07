{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.codeServices.enable =
    lib.mkEnableOption "shared LSP, manual formatting and diagnostics"
    // {
      default = true;
    };

  config = lib.mkIf config.features.codeServices.enable {
    specs = {
      nvim-lspconfig = {
        data = mvimPkgs.vimPlugins.nvim-lspconfig;
        lazy = true;
      };
      conform-nvim = {
        data = mvimPkgs.vimPlugins.conform-nvim;
        lazy = true;
      };
      none-ls-nvim = {
        data = mvimPkgs.vimPlugins.none-ls-nvim;
        lazy = true;
      };
      plenary-nvim = {
        data = mvimPkgs.vimPlugins.plenary-nvim;
        lazy = true;
      };
      trouble-nvim = {
        data = mvimPkgs.vimPlugins.trouble-nvim;
        lazy = true;
      };
      snacks-nvim = {
        data = mvimPkgs.vimPlugins.snacks-nvim;
        lazy = true;
      };
    };
  };
}
