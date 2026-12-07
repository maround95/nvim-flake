{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.sessions.enable =
    lib.mkEnableOption "named worktree sessions and the dashboard"
    // {
      default = true;
    };

  config = lib.mkIf config.features.sessions.enable {
    specs.mini-sessions = {
      data = mvimPkgs.vimPlugins.mini-sessions;
      lazy = true;
    };
  };
}
