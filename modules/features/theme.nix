{ ... }:
{
  # The rice: one palette + font, read by niri.nix, noctalia.nix, ghostty.nix, desktop.nix
  # and shell/fish.nix (prompt) via `self.lib.theme`, so a retheme is an edit here only.
  # Looks were tried out first in rice-preview.nix (`nix run .#rice-<name>`); this is its
  # "sakura-gohu".
  #
  # Sakura: hard electric blue on near-black, with hot pink as the second colour and white
  # highlights; fully saturated ANSI colours in the terminal. IoskeleyMono font.
  # Square corners, 2px borders, no blur or shadows.
  flake.lib.theme = {
    # IoskeleyMono (features/fonts/ioskeley.nix): a free Iosevka build styled after
    # Berkeley Mono. A vector font, so any size renders cleanly; no pixel grid to respect.
    # (Was GohuFont 14, a bitmap font that was only crisp at 14pt or 21pt on this display.)
    font = "IoskeleyMonoTerm Nerd Font Mono";
    fontSize = 15;

    colors = {
      bg = "#05060d";
      surface = "#0a0c18"; # bars, panels
      surfaceVariant = "#141a33"; # raised boxes, selections
      outline = "#2a3566";
      fg = "#eef2ff";
      muted = "#6c78a8";
      accent = "#3a6dff"; # blue: focus, cursor, active workspace, directory
      secondary = "#ff3d9a"; # pink: hostname, clock, git branch
      tertiary = "#ffffff"; # white highlights: username
      error = "#ff3d5a";
      inactiveBorder = "#151d3d";
    };

    # The terminal's 16 ANSI colours (normal 0-7, then bright 8-15).
    palette = [
      "#141a33" # black
      "#ff3d5a" # red
      "#4de0a0" # green
      "#ffd23d" # yellow
      "#3a6dff" # blue
      "#ff3d9a" # magenta
      "#3dd2ff" # cyan
      "#dfe4f5" # white
      "#34406e"
      "#ff6b82"
      "#7aeec0"
      "#ffe27a"
      "#7095ff"
      "#ff79b8"
      "#7ae0ff"
      "#ffffff"
    ];
  };
}
