{ self, inputs, ... }:
{
  perSystem =
    { pkgs, lib, system, ... }:
    {
      # A Wayland shell, so Linux-only for the same reasons as niri.nix — see the guard
      # rationale documented there.
      packages = lib.optionalAttrs (lib.hasSuffix "-linux" system) {
        myNoctalia = inputs.wrapper-modules.wrappers.noctalia-shell.wrap {
          inherit pkgs;
          settings = {

          };
        };
      };
    };
}
