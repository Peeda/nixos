{ inputs, ... }:
{
  # Consolidated user package set: the CLI/dev/app packages that used to live inline in
  # fish.nix, plus the GUI apps pulled out of the host configuration.nix.
  flake.homeManagerModules.packages =
    { pkgs, config, ... }:
    {
      programs.firefox.enable = true;
      # Home Manager's default flips to the XDG path at stateVersion 26.05; we're on
      # 25.11, so opt in early and explicitly rather than have it change under us.
      # Requires a one-time `mv ~/.mozilla/firefox ~/.config/mozilla/firefox`.
      programs.firefox.configPath = "${config.xdg.configHome}/mozilla/firefox";

      home.packages =
        with pkgs;
        [
          eza
          krabby
          lazygit
          vscode.fhs
          conda
          zip
          unzip
          powertop
          sysstat
          vim
          (python3.withPackages (
            ps: with ps; [
              pytz
              # other deps here
            ]
          ))
          jdk
          jetbrains.idea
          typst
          # jetbrains-toolbox

          # texlive.combine is deprecated (removed in Nixpkgs 27.05). texliveFull is
          # scheme-full via the new withPackages API; enumitem and libertine are already
          # in scheme-full, but stay listed to keep the dependency explicit.
          (texliveFull.withPackages (ps: [
            ps.enumitem
            ps.libertine
          ]))
          nodejs
          gcc
          just
          gnumake
          cmake
          liburing
          imhex
          trash-cli
          zulip
          blender
          libreoffice
          claude-code
          gdb
          obsidian
          # GUI apps moved out of hosts/fw_13/configuration.nix
          spotify
          brave
        ]
        ++ [
          inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
    };
}
