{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.json.enable =
    lib.mkEnableOption "JSON/JSONC services and JSON5 formatting"
    // {
      default = true;
    };

  config = lib.mkIf (config.features.codeServices.enable && config.features.languages.json.enable) {
    runtimePkgs = with mvimPkgs; [
      vscode-langservers-extracted
      prettier
    ];
    # Early vim.lsp.config defaults need the catalog before Lazy/native exrc.
    specs.schemastore-nvim = {
      data = mvimPkgs.vimPlugins.SchemaStore-nvim;
      lazy = false;
    };
  };
}
