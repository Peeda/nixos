{ ... }:
{
  # Linux-only tooling. Split out of packages.nix so a darwin host can import the
  # cross-platform set without these: several are Linux-only by nature (powertop,
  # sysstat, liburing), several simply aren't built for darwin (vlc, conda, zulip,
  # libreoffice), and `vscode.fhs` *eval-errors* there because buildFHSEnv is
  # Linux-only. gcc is here deliberately too — clang is the native toolchain on darwin.
  flake.homeManagerModules.packages-linux =
    { pkgs, ... }:
    {
      services.syncthing.enable = true;
      services.syncthing.tray.enable = true;
      home.packages = with pkgs; [
        openconnect
        vlc
        conda
        powertop
        sysstat
        liburing
        zulip
        libreoffice
        vscode.fhs
        gdb
        gcc
      ];
    };
}
