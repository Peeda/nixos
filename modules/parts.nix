{ lib, flake-parts-lib, ... }:
{
  # flake-parts declares `nixosModules` out of the box but not `homeManagerModules`, so
  # declare it here as a mergeable attrset to let feature files each contribute one.
  options.flake = flake-parts-lib.mkSubmoduleOptions {
    homeManagerModules = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.unspecified;
      default = { };
      description = "Home Manager modules exposed by this flake.";
    };
  };

  config = {
    # Linux only: the darwin host was removed (it lives on in git history).
    systems = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
