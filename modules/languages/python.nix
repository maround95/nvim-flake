{
  config,
  lib,
  mvimPkgs,
  ...
}:
let
  adapterPython = mvimPkgs.python3.withPackages (ps: [ ps.debugpy ]);
in
{
  options.features.languages.python.enable =
    lib.mkEnableOption "Python intelligence, formatting and optional debugging"
    // {
      default = true;
    };

  config = lib.mkIf config.features.languages.python.enable (
    lib.mkMerge [
      {
        treesitter.parsers = [
          "python"
          "rst"
        ];
      }
      (lib.mkIf config.features.codeServices.enable {
        runtimePkgs = with mvimPkgs; [
          basedpyright
          ruff
        ];
      })
      (lib.mkIf config.features.debugging.enable {
        specs.nvim-dap-python = {
          data = mvimPkgs.vimPlugins.nvim-dap-python;
          lazy = true;
        };
        # Adapter-only: do not put this interpreter on the application's PATH.
        info.debugging.python = "${adapterPython}/bin/python";
      })
    ]
  );
}
