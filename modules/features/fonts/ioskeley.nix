{ ... }:
{
  # IoskeleyMono: a free (OFL) Iosevka build styled after Berkeley Mono.
  # https://github.com/ahatem/IoskeleyMono — the "Term" variant (strict monospace, no
  # ligature-width tricks) patched with Nerd Font glyphs, so the prompt's icons render.
  # Only the Normal-width "Nerd Font Mono" family is installed (fontconfig name
  # "IoskeleyMonoTerm Nerd Font Mono"); the release also ships SemiCondensed variants.
  perSystem =
    { pkgs, ... }:
    {
      packages.ioskeleyMono = pkgs.stdenvNoCC.mkDerivation rec {
        pname = "ioskeley-mono-term-nerd-font";
        version = "2.2.0";
        src = pkgs.fetchurl {
          url = "https://github.com/ahatem/IoskeleyMono/releases/download/v${version}/IoskeleyMono-Term-NerdFont.zip";
          hash = "sha256-JcYBsaVh9zy7A2aTEUiGFFGpckY3GNJedr+Gn9PVR1Q=";
        };
        nativeBuildInputs = [ pkgs.unzip ];
        unpackPhase = ''
          unzip -q $src 'Normal/IoskeleyMonoTermNerdFontMono-*.ttf'
        '';
        installPhase = ''
          install -Dm644 -t $out/share/fonts/truetype Normal/*.ttf
        '';
        meta.license = pkgs.lib.licenses.ofl;
      };
    };
}
