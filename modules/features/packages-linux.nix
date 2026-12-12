{ ... }:
{
  # Syncthing: the only way files arrive on this machine. Its identity and config
  # (~/.local/state/syncthing) and the ~/Sync folder are whitelisted in
  # hosts/fw_13/persistence.nix, so the device ID survives the per-boot wipe.
  # No tray (there's no system tray); the GUI is at http://localhost:8384.
  flake.homeManagerModules.packages-linux =
    { ... }:
    {
      services.syncthing.enable = true;
    };
}
