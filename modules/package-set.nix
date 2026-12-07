{ inputs }:
{
  config,
  pkgs,
  lib,
  ...
}:
{
  options.packageOverrides = lib.mkOption {
    type = lib.types.listOf lib.types.raw;
    default = [ ];
    description = "Private package-set overlays, applied after required pins and patches.";
  };

  config._module.args.mvimPkgs = pkgs.extend (
    lib.composeManyExtensions ([ (import ./packages { inherit inputs; }) ] ++ config.packageOverrides)
  );
}
