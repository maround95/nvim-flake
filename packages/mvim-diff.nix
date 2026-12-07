{
  perSystem =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      packages.mvim-diff = pkgs.writeShellApplication {
        name = "mvim-diff";
        text = ''
          if [ "$#" -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then
            echo "usage: mvim-diff LEFT RIGHT" >&2
            exit 2
          fi
          case "$1" in
            /*) export MVIM_DIFF_LEFT="$1" ;;
            *) export MVIM_DIFF_LEFT="$PWD/$1" ;;
          esac
          case "$2" in
            /*) export MVIM_DIFF_RIGHT="$2" ;;
            *) export MVIM_DIFF_RIGHT="$PWD/$2" ;;
          esac
          exec ${lib.getExe' config.packages.mvim "mvim"} -c 'lua require("mvim.features.git-review.diff").open()'
        '';
      };
    };
}
