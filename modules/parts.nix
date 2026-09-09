{ lib, flake-parts-lib, ... }:
{
  # flake-parts declares `nixosModules` out of the box but not `homeManagerModules` or
  # `darwinModules`, so declare them here as mergeable attrsets to let feature files each
  # contribute one.
  options.flake = flake-parts-lib.mkSubmoduleOptions {
    homeManagerModules = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.unspecified;
      default = { };
      description = "Home Manager modules exposed by this flake.";
    };

    darwinModules = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.unspecified;
      default = { };
      description = "nix-darwin modules exposed by this flake.";
    };
  };

  config = {
    # No "x86_64-darwin": nixpkgs 26.11 dropped support for it outright, so any
    # perSystem output for that system fails to evaluate. Intel Macs would need the
    # nixpkgs-26.05-darwin branch. The Mac host (hosts/mac) is Apple Silicon.
    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
}
