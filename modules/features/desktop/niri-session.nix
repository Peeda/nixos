{ self, ... }:
{
  # System side of the niri desktop: the session, a TTY greeter, and what niri needs from
  # the system (portals, polkit, battery info for the bar). The compositor's own config is the
  # wrapped package in features/niri.nix; the shell is noctalia (features/noctalia.nix).
  flake.nixosModules.niriSession =
    { pkgs, lib, ... }:
    let
      niri = self.packages.${pkgs.stdenv.hostPlatform.system}.myNiri;
    in
    {
      # Installs the session (niri-session, niri.service, wayland-sessions entry), xdg
      # portals (gnome + gtk) and polkit, using the wrapped package.
      programs.niri = {
        enable = true;
        package = niri;
      };

      # Plain TTY greeter: no display-manager stack, nothing graphical before login.
      services.greetd = {
        enable = true;
        settings.default_session.command = "${lib.getExe pkgs.tuigreet} --time --remember --cmd niri-session";
      };

      # noctalia's battery widget reads from upower. Its lock screen authenticates through
      # the stock `login` PAM service, so no extra PAM entry is needed.
      services.upower.enable = true;

      # The dconf service, so the color-scheme setting in features/desktop/desktop.nix (and
      # noctalia's gsettings sync) can be written and read by the portal.
      programs.dconf.enable = true;
    };
}
