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
      # Only the non-default settings distilled from an `rc2nix` dump are declared here.
      home-manager.users.peter = {
        imports = [ inputs.plasma-manager.homeModules.plasma-manager ];
        programs.plasma = {
          enable = true;

          kwin.virtualDesktops = {
            number = 3;
            rows = 1;
          };

          kwin.nightLight = {
            enable = true;
            mode = "location";
            location = {
              latitude = "40.7128";
              longitude = "-74.0060";
            };
            temperature.night = 2700;
          };

          input.keyboard.options = [ "caps:escape" ];

          input.touchpads = [
            {
              name = "PIXA3854:00 093A:0274 Touchpad";
              vendorId = "2362";
              productId = "628";
              naturalScroll = true;
              scrollSpeed = 0.3;
            }
          ];

          shortcuts = {
            "services/com.mitchellh.ghostty.desktop"._launch = "Meta+Return";

            # Custom desktop switching on Meta+1/2/3 (default is Ctrl+F1/2/3). Meta+N
            # defaults to activating taskbar apps, so those are emptied to free the keys.
            kwin."Switch to Desktop 1" = [ "Ctrl+F1" "Meta+1" ];
            kwin."Switch to Desktop 2" = [ "Ctrl+F2" "Meta+2" ];
            kwin."Switch to Desktop 3" = [ "Ctrl+F3" "Meta+3" ];
            kwin."Window to Desktop 1" = "Meta+!";
            kwin."Window to Desktop 2" = "Meta+@";
            kwin."Window to Desktop 3" = "Meta+#";
            plasmashell."activate task manager entry 1" = [ ];
            plasmashell."activate task manager entry 2" = [ ];
            plasmashell."activate task manager entry 3" = [ ];
          };

          # HiDPI scaling for Xwayland apps (no dedicated high-level option).
          configFile.kwinrc.Xwayland.Scale = 1.5;
        };
      };
    };
}
