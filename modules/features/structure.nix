{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.structure.enable = lib.mkEnableOption "Tree-sitter and structural editing" // {
    default = true;
  };

  config = lib.mkIf config.features.structure.enable {
    treesitter.parsers = [
      "bash"
      "c"
      "cpp"
      "cuda"
      "cmake"
      "ninja"
      "dockerfile"
      "helm"
      "gotmpl"
      "json"
      "json5"
      "yaml"
      "toml"
      "markdown"
      "markdown_inline"
      "html"
      "css"
      "javascript"
      "jsdoc"
      "latex"
      "xml"
      "lua"
      "luadoc"
      "luap"
      "nix"
      "python"
      "rst"
      "haskell"
      "rust"
      "ron"
      "java"
      "kotlin"
      "diff"
      "git_config"
      "gitcommit"
      "git_rebase"
      "gitignore"
      "gitattributes"
      "vim"
      "vimdoc"
      "query"
      "regex"
      "printf"
      "comment"
    ];
    runtimePkgs = with mvimPkgs; [
      stdenv.cc
      tree-sitter
      curl
      gnutar
      gzip
    ];
    specs = {
      nvim-treesitter-textobjects = {
        data = mvimPkgs.vimPlugins.nvim-treesitter-textobjects;
        lazy = true;
        # The shared withPlugins provider already supplies Tree-sitter.
        pluginDeps = false;
      };
      mini-ai = {
        data = mvimPkgs.vimPlugins.mini-ai;
        lazy = true;
      };
      mini-surround = {
        data = mvimPkgs.vimPlugins.mini-surround;
        lazy = true;
      };
      ts-comments-nvim = {
        data = mvimPkgs.vimPlugins.ts-comments-nvim;
        lazy = true;
      };
      nvim-ts-autotag = {
        data = mvimPkgs.vimPlugins.nvim-ts-autotag;
        lazy = true;
      };
    };
  };
}
