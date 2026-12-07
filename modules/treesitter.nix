{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.treesitter.parsers = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Shared Nix-managed parser selection; feature and language modules append names.";
  };

  config = lib.mkIf (config.treesitter.parsers != [ ]) {
    specs.nvim-treesitter = {
      data = mvimPkgs.vimPlugins.nvim-treesitter.withPlugins (
        parsers: map (name: parsers.${name}) (lib.unique config.treesitter.parsers)
      );
      lazy = true;
      # Upstream collects parser/query dependencies into eager runtime resources.
      pluginDeps = "startup";
    };
  };
}
