{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.yaml.enable =
    lib.mkEnableOption "YAML and Helm language services and tools"
    // {
      default = true;
    };

  config = lib.mkIf (config.features.codeServices.enable && config.features.languages.yaml.enable) {
    runtimePkgs = with mvimPkgs; [
      yaml-language-server
      helm-ls
      prettier
    ];
    specs = {
      helm-ls-nvim = {
        data = mvimPkgs.vimPlugins.helm-ls-nvim;
        lazy = true;
      };
      # Early vim.lsp.config defaults need the catalog before Lazy/native exrc.
      schemastore-nvim = {
        data = mvimPkgs.vimPlugins.SchemaStore-nvim;
        lazy = false;
      };
    };
  };
}
