{ self, inputs, ... }:
{
  perSystem =
    { pkgs, lib, system, ... }:
    {
      # niri is a Wayland compositor: Linux-only. Without this guard the attribute is
      # declared for the darwin systems in parts.nix too, and `nix flake check` fails.
      #
      # Two subtleties in how the guard is written:
      #  - Gate on the `system` string, not `pkgs.stdenv.hostPlatform`. flake-parts derives
      #    `pkgs` from `config`, so deciding what this module defines based on `pkgs` is
      #    circular and evaluates to an infinite recursion.
      #  - Guard the inner attrset, not the module body. Returning a conditional top-level
      #    shape defeats flake-parts' static heuristic for `perSystem.formatter` and errors
      #    with "could not determine statically that no formatter is defined".
      packages = lib.optionalAttrs (lib.hasSuffix "-linux" system) {
        myNiri = inputs.wrapper-modules.wrappers.niri.wrap {
          inherit pkgs;
          settings = {
            input.keyboard = {
              xkb.layout = "us, ua";
            };
            layout.gaps = 5;
            binds = {
              "Mod+Return".spawn-sh = lib.getExe pkgs.ghostty;
              "Mod+Shift+Q".close-window = null;
            };
          };
        };
      };
    };
}
