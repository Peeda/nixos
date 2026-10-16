{ self, ... }:
{
  # Host/system config for the Apple Silicon Mac. Everything user-facing comes in via
  # self.darwinModules.home, which imports the same homeManagerModules.common the
  # Framework uses.
  flake.darwinModules.myMacConfiguration =
    { pkgs, ... }:
    {
      imports = [ self.darwinModules.home ];

      nixpkgs.hostPlatform = "aarch64-darwin";
      # Same as hosts/fw_13/configuration.nix: claude-code, spotify, obsidian et al.
      nixpkgs.config.allowUnfree = true;

      # nix-darwin's activation check is literally `[[ -e /usr/local/bin/determinate-nixd ]]`
      # (nix-darwin modules/system/checks.nix), gated on `nix.enable`. That file is installed
      # only by the Determinate *distribution* — `nix-installer --determinate` or their pkg —
      # not by upstream Nix nor by the DetSys installer in its default vanilla mode. So this
      # host assumes plain Nix and manages `nix.*` itself. If Determinate is ever installed
      # here, either set `nix.enable = false` (which makes this whole `nix.*` tree inert) or
      # add the `determinate` flake and use `determinateNix.enable = true` to keep settings
      # declarative.
      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];

      system.stateVersion = 6;
      # Required by newer nix-darwin for any option scoped to a specific user.
      system.primaryUser = "peter";

      # The Framework gets these from hosts/fw_13/configuration.nix, which the Mac never
      # imports — and features/ghostty.nix asks for JetBrainsMono Nerd Font by name.
      fonts.packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        noto-fonts-cjk-sans
        fira-sans
        fira-math
      ];

      # Parity with the caps:escape set for Plasma in features/desktop/plasma.nix.
      system.keyboard.enableKeyMapping = true;
      system.keyboard.remapCapsLockToEscape = true;

      # GUI apps come from Homebrew rather than Nix: several don't build on darwin at all
      # (ghostty, vscode.fhs, vlc, zulip, libreoffice), and casks link system frameworks
      # instead of carrying private closures — roughly 26 GiB that never enters the store.
      # Homebrew itself must be installed by hand once; nix-darwin only drives it.
      #
      # cleanup = "none" so a first switch can't uninstall anything already on the machine.
      # Tighten to "uninstall" once this list is known to be complete.
      homebrew = {
        enable = true;
        onActivation.cleanup = "none";
        casks = [
          "ghostty"
          "brave-browser"
          "visual-studio-code"
          "intellij-idea"
          "obsidian"
          "spotify"
          "vlc"
          "zulip"
        ];
      };
    };
}
