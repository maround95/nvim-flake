{ config, inputs, ... }:
{
  flake.wrappers.mvim =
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

        binName = "mvim";
        package = mvimPkgs.neovim-unwrapped;
      }
    )).config;

  perSystem = { pkgs, ... }: {
    packages.mvim = config.flake.wrappers.mvim.wrap { inherit pkgs; };
  };
}
