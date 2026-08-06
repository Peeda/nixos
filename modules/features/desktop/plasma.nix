{ inputs, ... }:
{
  flake.nixosModules.plasma =
    { ... }:
    {
      # KDE Plasma 6 desktop + SDDM (moved out of the host configuration.nix).
      services.xserver.enable = true;
      services.displayManager.sddm.enable = true;
      services.desktopManager.plasma6.enable = true;

      # Declarative Plasma config via plasma-manager, mirroring the nixvim per-user-import idiom.
      home-manager.users.peter = {
        imports = [ inputs.plasma-manager.homeModules.plasma-manager ];
        programs.plasma.enable = true;
      };
    };
}
