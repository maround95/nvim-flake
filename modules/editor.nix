{
  config,
  lib,
  mvimPkgs,
  ...
}:
let
  configPath = builtins.toJSON (
    toString (
      builtins.path {
        path = ../config;
        name = "mvim-config";
      }
    )
  );
in
{
  imports = [
    ./treesitter.nix

    ./features/ui.nix
    ./features/code-services.nix
    ./features/structure.nix
    ./features/typing.nix
    ./features/files.nix
    ./features/git-workspace.nix
    ./features/buffers.nix
    ./features/debugging.nix
    ./features/sessions.nix
    ./features/utilities.nix
    ./features/git-review.nix

    ./languages/nix.nix
    ./languages/lua.nix
    ./languages/python.nix
    ./languages/rust.nix
    ./languages/cpp.nix
    ./languages/cmake.nix
    ./languages/haskell.nix
    ./languages/shell.nix
    ./languages/docker.nix
    ./languages/yaml.nix
    ./languages/json.nix
    ./languages/toml.nix
    ./languages/markdown.nix
  ];

  options.features.icons.enable = lib.mkEnableOption "the optional mini.icons plugin" // {
    default = true;
  };

  config = {
    settings.config_directory = lib.generators.mkLuaInline ''
      (function()
        local path = vim.env.MVIM_UNWRAP
        if not path or path == "" then return ${configPath} end
        if vim.fn.isdirectory(path) ~= 1 or vim.fn.filereadable(path .. "/init.lua") ~= 1 then
          error("MVIM_UNWRAP must name a config directory containing readable init.lua: " .. path)
        end
        return vim.fn.fnamemodify(path, ":p")
      end)()
    '';
    envDefault = lib.mapAttrs (_: lib.mkDefault) {
      MVIM_COLORSCHEME = "nightfox";
      MVIM_TRANSPARENT = "0";
    };
    info.features = config.features;
    info.extraLazySpecs = lib.mkDefault [ ];
    runtimePkgs = lib.optionals mvimPkgs.stdenv.hostPlatform.isLinux (
      with mvimPkgs;
      [
        wl-clipboard
        xclip
      ]
    );
    specs = {
      host-config = {
        pname = "host-config";
        data = lib.mkDefault null;
      };
      lazy-nvim.data = mvimPkgs.vimPlugins.lazy-nvim;
      nightfox-nvim.data = mvimPkgs.vimPlugins.nightfox-nvim;
      mini-icons = lib.mkIf config.features.icons.enable {
        data = mvimPkgs.vimPlugins.mini-icons;
        lazy = true;
      };
    };
  };
}
