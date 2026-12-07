{ config, inputs, ... }:
{
  flake.wrappers.mvim-nightly =
    (inputs.nix-wrapper-modules.lib.evalModule (
      { mvimPkgs, ... }:
      {
        imports = [
          inputs.nix-wrapper-modules.wrapperModules.neovim
          ../modules/common.nix
          ../modules/navigation.nix
          (import ../modules/package-set.nix { inherit inputs; })
          ../modules/editor.nix
        ];

        binName = "mvim-nightly";
        package = mvimPkgs.mvim-nightly-unwrapped;
      }
    )).config;

  perSystem = { pkgs, ... }: {
    packages.mvim-nightly = config.flake.wrappers.mvim-nightly.wrap { inherit pkgs; };
  };
}
