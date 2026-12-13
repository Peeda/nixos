{ ... }:
{
  # The rice: one palette + font, read by niri.nix, noctalia.nix, ghostty.nix, desktop.nix
  # and shell/fish.nix (prompt) via `self.lib.theme`, so a retheme is an edit here only.
  # Looks were tried out first in rice-preview.nix (`nix run .#rice-<name>`); this is its
  # "sakura-gohu".
  #
  # Sakura: hard electric blue on near-black, with hot pink as the second colour and white
  # highlights; fully saturated ANSI colours in the terminal. GohuFont, a bitmap font.
  # Square corners, 2px borders, no blur or shadows.
  flake.lib.theme = {
    # Gohu is a bitmap font with an 11px and a 14px design. At the laptop's 1.5 scale
    # 1pt = 2 device px, so a design stays crisp only at whole multiples of its grid:
    # GohuFont 14 at 14pt (28px, 2x) or 21pt; GohuFont 11 at 11pt (22px) or 16.5pt.
    font = "GohuFont 14 Nerd Font";
    fontSize = 14;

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
