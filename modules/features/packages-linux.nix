{ self, ... }:
{
  # Syncthing: the only way files arrive on this machine. Its identity and config
  # (~/.local/state/syncthing) and the ~/Sync folder are whitelisted in
  # hosts/fw_13/persistence.nix, so the device ID survives the per-boot wipe.
  # No tray (there's no system tray); the GUI is at http://localhost:8384.
  flake.homeManagerModules.packages-linux =
    { pkgs, ... }:
    {
      services.syncthing.enable = true;

      # The locked Firefox from browser.nix. Mod+B spawns it by store path, but installing it
      # also puts `firefox` on PATH and its .desktop entry in the launcher.
      home.packages = [ self.packages.${pkgs.stdenv.hostPlatform.system}.lockedFirefox ];
    };
}
