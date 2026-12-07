{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.docker.enable =
    lib.mkEnableOption "Dockerfile and Compose language services and tools"
    // {
      default = true;
    };

  config = lib.mkIf (config.features.codeServices.enable && config.features.languages.docker.enable) {
    runtimePkgs = with mvimPkgs; [
      dockerfile-language-server
      docker-compose-language-service
      haskell.packages.ghc910.hadolint
      prettier
    ];
  };
}
