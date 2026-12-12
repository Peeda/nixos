{ ... }:
{
  # The rice: one palette + font, read by niri.nix, noctalia.nix, ghostty.nix and desktop.nix
  # via `self.lib.theme`, so a retheme is an edit here only.
  #
  # Retro: Gruvbox Dark Hard (warm, 70s-terminal browns/ambers) with Departure Mono, a
  # pixel font. Square corners, solid surfaces, no blur or shadows, and short, plain
  # animations.
  flake.lib.theme = {
    font = "DepartureMono Nerd Font";
    # Departure Mono is drawn on an 11px grid; multiples of 11 keep it crisp.
    fontSize = 11;

    colors = {
      bg = "#1d2021"; # bg0_h
      bg1 = "#282828";
      bg2 = "#3c3836";
      fg = "#ebdbb2";
      muted = "#928374";
      yellow = "#fabd2f";
      orange = "#fe8019";
      red = "#fb4934";
      green = "#b8bb26";
      aqua = "#8ec07c";
    };

    # Matching built-in schemes in the apps that ship one.
    ghosttyTheme = "Gruvbox Dark Hard";
    noctaliaScheme = "Gruvbox";
  };
}
