{ inputs }:
final: prev:
let
  system = prev.stdenv.hostPlatform.system;
  # Keep the mini modules together, including the nested session exit-save fix.
  miniRevision = "98b42cdb64ca6ab36ec4f5a623f983a9fd579a96";
  miniSource = final.fetchFromGitHub {
    owner = "nvim-mini";
    repo = "mini.nvim";
    rev = miniRevision;
    hash = "sha256-Kl96cp3rZDsrra2xPQ4Q64ZymS6Pa/I26o6GOPd6CEU=";
  };
in
{
  mvim-nightly-unwrapped = inputs.neovim-nightly.packages.${system}.default;
  vimPlugins = prev.vimPlugins.extend (
    _: pluginsPrev:
    let
      mini =
        module:
        pluginsPrev."mini-${module}".overrideAttrs {
          src = miniSource;
          version = miniRevision;
          # Keep each original pname and expose only its own module/help.
          installPhase = ''
            runHook preInstall
            mkdir -p "$out/lua/mini" "$out/doc"
            cp lua/mini/${module}.lua "$out/lua/mini/"
            cp doc/mini-${module}.txt "$out/doc/"
            runHook postInstall
          '';
        };
    in
    {
      atone-nvim = final.callPackage ./atone.nix { };
      mini-ai = mini "ai";
      mini-icons = mini "icons";
      mini-keymap = mini "keymap";
      mini-surround = mini "surround";
      mini-sessions = mini "sessions";
      # The companion and lifecycle hooks must match mvim.features.files.yazi.
      yazi-nvim = pluginsPrev.yazi-nvim.overrideAttrs (old: {
        src = inputs.plugins-yazi-nvim;
        version = inputs.plugins-yazi-nvim.shortRev;
        patches = (old.patches or [ ]) ++ [
          ../../patches/yazi-nvim-persistent-hooks.patch
        ];
        doCheck = false;
        doInstallCheck = false;
      });
      # Retain inherited-class resolution and the narrow nixd reference filter.
      flake-nav-nvim = final.vimUtils.buildVimPlugin {
        pname = "flake-nav-nvim";
        version = inputs.plugins-flake-nav-nvim.rev;
        src = inputs.plugins-flake-nav-nvim;
        patches = [
          ../../patches/flake-nav-inherited-classes.patch
          ../../patches/flake-nav-nixd-references.patch
        ];
        doCheck = false;
      };
    }
  );
}
