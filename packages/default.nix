{ lib, ... }:
{
  imports = [
    ./mvim.nix
    ./mvim-nightly.nix
    ./mvim-scrollback.nix
    ./mvim-diff.nix
  ];

  # Allow the product files to contribute wrappers without exporting module forms.
  options.flake = lib.mkOption {
    type = lib.types.submoduleWith {
      modules = [
        {
          options.wrappers = lib.mkOption {
            type = lib.types.lazyAttrsOf lib.types.raw;
            default = { };
            description = "Configured editors consumed through their direct .wrap API.";
          };
        }
      ];
    };
  };

  config.perSystem = { config, ... }: {
    packages.default = config.packages.mvim;
  };
}
