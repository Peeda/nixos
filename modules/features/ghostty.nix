{ ... }:
{
  flake.homeManagerModules.ghostty =
    { pkgs, lib, ... }:
    {
      programs.ghostty = {
        enable = true;
        # pkgs.ghostty is Linux-only (meta.platforms), so on darwin Ghostty is installed
        # as a Homebrew cask instead. The HM module guards its package/systemd/dbus wiring
        # on `package != null`, so the settings below still get written to
        # ~/.config/ghostty/config — which macOS Ghostty reads.
        package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
        settings.window-decoration = false;
        settings.fullscreen = true;
        settings.mouse-hide-while-typing = true;
        settings.font-size = 12;
        settings.font-family = "JetBrainsMono Nerd Font";
        settings.shell-integration-features = "ssh-env,ssh-terminfo";
      };
    };
}
