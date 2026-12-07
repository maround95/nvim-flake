{ config, lib, ... }:
{
  options.navigation = lib.genAttrs [ "left" "right" "up" "down" ] (
    direction:
    lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Host executable for ${direction} navigation at an editor split edge; empty disables it.";
    }
  );

  config = {
    envDefault = lib.mapAttrs' (
      direction: executable:
      lib.nameValuePair "MVIM_NAV_${lib.toUpper direction}" (lib.mkDefault executable)
    ) config.navigation;

    specs.mvim-utils = {
      pname = "mvim-utils";
      lazy = false;
      data = builtins.path {
        path = ../shared;
        name = "mvim-utils";
      };
    };
  };
}
