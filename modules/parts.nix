{ lib, flake-parts-lib, ... }:
{
  # flake-parts declares `nixosModules` out of the box but not `homeManagerModules`,
  # so declare it here as a mergeable attrset to let feature files each contribute one.
  options.flake = flake-parts-lib.mkSubmoduleOptions {
    homeManagerModules = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.unspecified;
      default = { };
      description = "Home Manager modules exposed by this flake.";
    };
  };

  config = {
    systems = [
      "x86_64-linux"
      "x86_64-darwin"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
}
