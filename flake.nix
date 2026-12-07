{
  description = "Nix-managed mvim";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    nix-wrapper-modules = {
      url = "github:nix-community/nix-wrapper-modules/acb68df0aab906f1200454e76e7ee0d2447d071a";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neovim-nightly.url = "github:nix-community/neovim-nightly-overlay";
    neovim-nightly-scrollback.url = "github:nix-community/neovim-nightly-overlay/fbd64d42f0fa18898a17a8fa1cef638433dbfc48";
    plugins-flake-nav-nvim = {
      url = "github:JeffDess/flake-nav.nvim/16807df1b5770cd0972ae223837b73a205267c06";
      flake = false;
    };
    plugins-yazi-nvim = {
      url = "github:mikavilpas/yazi.nvim/6bac6f9547c0b73bb8888c1bd86f1f697fde3098";
      flake = false;
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      imports = [ ./packages ];
    };
}
