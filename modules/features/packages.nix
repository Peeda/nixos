{ ... }:
{
  # peter's CLI set. Deliberately small on this branch; add back as needed.
  flake.homeManagerModules.packages =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        zotero
        eza
        lazygit
        zip
        unzip
        vim
        (python3.withPackages (
          ps: with ps; [
            pytz
          ]
        ))
        typst
        just
        trash-cli
      ];
    };
}
