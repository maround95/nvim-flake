{
  config,
  lib,
  mvimPkgs,
  ...
}:
{
  options.features.languages.haskell.enable =
    lib.mkEnableOption "Haskell/Cabal intelligence, REPL and manual formatting"
    // {
      default = true;
    };

  config =
    lib.mkIf (config.features.codeServices.enable && config.features.languages.haskell.enable)
      {
        treesitter.parsers = [ "haskell" ];
        specs.haskell-tools-nvim = {
          data = mvimPkgs.vimPlugins.haskell-tools-nvim;
          lazy = true;
        };
        # GHC/Stack remain project-owned; HLS must match the project's compiler.
        runtimePkgs = with mvimPkgs; [
          haskell-language-server
          fourmolu
          haskellPackages.cabal-fmt
          cabal-install
        ];
      };
}
