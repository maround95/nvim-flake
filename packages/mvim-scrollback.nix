{ config, inputs, ... }:
{
  flake.wrappers.mvim-scrollback =
    (inputs.nix-wrapper-modules.lib.evalModule (
      { pkgs, ... }:
      {
        imports = [
          inputs.nix-wrapper-modules.wrapperModules.neovim
          ../modules/common.nix
          ../modules/navigation.nix
        ];

        binName = "mvim-scrollback";
        package =
          inputs.neovim-nightly-scrollback.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs
            (old: {
              patches = (old.patches or [ ]) ++ [
                ../patches/gk_gj_sms.patch
                ../patches/no_sms_markers.patch
              ];
            });
        settings.config_directory = builtins.path {
          path = ../scrollback;
          name = "mvim-scrollback-config";
        };
      }
    )).config;

  perSystem = { pkgs, ... }: {
    packages.mvim-scrollback = config.flake.wrappers.mvim-scrollback.wrap { inherit pkgs; };
  };
}
