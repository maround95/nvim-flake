{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.toml.enable =
    lib.mkEnableOption "TOML language services and formatting"
    // {
      default = true;
    };

  config = lib.mkIf (config.features.codeServices.enable && config.features.languages.toml.enable) {
    runtimePkgs = [ mvimPkgs.taplo ];
  };
}
