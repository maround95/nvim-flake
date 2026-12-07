{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.shell.enable =
    lib.mkEnableOption "shell language services and tools"
    // {
      default = true;
    };

  config = lib.mkIf (config.features.codeServices.enable && config.features.languages.shell.enable) {
    runtimePkgs = with mvimPkgs; [
      bash-language-server
      shfmt
      shellcheck
    ];
  };
}
