{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.utilities.enable =
    lib.mkEnableOption "undo, TODO navigation and Markdown previews"
    // {
      default = true;
    };

  config = lib.mkIf config.features.utilities.enable {
    treesitter.parsers = [
      "markdown"
      "markdown_inline"
    ];
    runtimePkgs = with mvimPkgs; [
      ripgrep
      lsof
      gnugrep
      gawk
    ];
    specs = {
      atone-nvim = {
        data = mvimPkgs.vimPlugins.atone-nvim;
        lazy = true;
      };
      todo-comments-nvim = {
        data = mvimPkgs.vimPlugins.todo-comments-nvim;
        lazy = true;
      };
      plenary-nvim = {
        data = mvimPkgs.vimPlugins.plenary-nvim;
        lazy = true;
      };
      render-markdown-nvim = {
        data = mvimPkgs.vimPlugins.render-markdown-nvim;
        lazy = true;
      };
      live-preview-nvim = {
        data = mvimPkgs.vimPlugins.live-preview-nvim;
        lazy = true;
      };
    };
  };
}
