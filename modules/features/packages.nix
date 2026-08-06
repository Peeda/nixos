{ inputs, ... }:
{
  # Consolidated user package set: the CLI/dev/app packages that used to live inline in
  # fish.nix, plus the GUI apps pulled out of the host configuration.nix.
  flake.homeManagerModules.packages =
    { pkgs, ... }:
    {
      programs.firefox.enable = true;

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
          python3
          jetbrains-toolbox
          (texlive.combine { inherit (texlive) scheme-full enumitem libertine; })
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
          inputs.zen-browser.packages.${pkgs.system}.default
        ];
    };
}
