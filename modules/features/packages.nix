{ ... }:
{
  # Cross-platform user packages: the CLI/dev tools that build and make sense on both
  # NixOS and darwin. Linux-only tooling lives in packages-linux.nix and GUI apps in
  # packages-gui.nix, so a darwin host can import this one alone.
  flake.homeManagerModules.packages =
    { pkgs, ... }:
    {
      home.packages =
        with pkgs;
        [
          eza
          krabby
          lazygit
          zip
          unzip
          vim
          (python3.withPackages (
            ps: with ps; [
              pytz
              # other deps here
            ]
          ))
          jdk
          typst

          # texlive.combine is deprecated (removed in Nixpkgs 27.05). texliveFull is
          # scheme-full via the new withPackages API; enumitem and libertine are already
          # in scheme-full, but stay listed to keep the dependency explicit.
          #
          # This is the single largest closure peter installs (~5.8 GiB). If disk on a
          # host ever matters, texliveMedium + these two packages is the lever.
          (texliveFull.withPackages (ps: [
            ps.enumitem
            ps.libertine
          ]))
          nodejs
          just
          gnumake
          cmake
          trash-cli
          claude-code
        ];
    };
}
