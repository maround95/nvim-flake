{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.markdown.enable =
    lib.mkEnableOption "Markdown/MDX language services and tools"
    // {
      default = true;
    };

  config =
    lib.mkIf (config.features.codeServices.enable && config.features.languages.markdown.enable)
      {
        runtimePkgs = with mvimPkgs; [
          marksman
          markdownlint-cli
          markdown-toc
          prettier
        ];
      };
}
