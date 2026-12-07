{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.lua.enable =
    lib.mkEnableOption "Lua intelligence, formatting and optional debugging"
    // {
      default = true;
    };

  config = lib.mkIf config.features.languages.lua.enable (
    lib.mkMerge [
      {
        treesitter.parsers = [
          "lua"
          "luadoc"
          "luap"
        ];
      }
      (lib.mkIf config.features.codeServices.enable {
        runtimePkgs = with mvimPkgs; [
          emmylua-ls
          stylua
        ];
        specs.lazydev-nvim = {
          data = mvimPkgs.vimPlugins.lazydev-nvim;
          lazy = true;
        };
      })
      (lib.mkIf config.features.debugging.enable {
        specs.one-small-step-for-vimkind = {
          data = mvimPkgs.vimPlugins.one-small-step-for-vimkind;
          lazy = true;
        };
      })
    ]
  );
}
