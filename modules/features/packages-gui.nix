{ inputs, ... }:
{
  # Desktop GUI applications. Linux-only in practice: on darwin these come from
  # Homebrew casks (see hosts/mac/configuration.nix), which keeps ~26 GiB of app
  # closures out of the Nix store and puts the apps where macOS expects them.
  flake.homeManagerModules.packages-gui =
    { pkgs, config, ... }:
    {
      programs.firefox.enable = true;
      # Home Manager's default flips to the XDG path at stateVersion 26.05; we're on
      # 25.11, so opt in early and explicitly rather than have it change under us.
      # Requires a one-time `mv ~/.mozilla/firefox ~/.config/mozilla/firefox`.
      #
      # This is also why firefox lives in the GUI (Linux-only) module rather than the
      # shared one: HM defaults configPath to `Library/Application Support/Firefox` on
      # darwin, and hardcoding the XDG path there would hide the profile from Firefox.app.
      programs.firefox.configPath = "${config.xdg.configHome}/mozilla/firefox";

      home.packages =
        with pkgs;
        [
          blender
          obsidian
          spotify
          brave
          jetbrains.idea
          imhex
          unityhub
          jetbrains.rider
          mono
          dotnet-sdk
          # jetbrains-toolbox
        ]
        ++ [
          inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
    };
}
