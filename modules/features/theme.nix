{ ... }:
{
  # The rice: one palette + font, read by niri.nix, noctalia.nix, ghostty.nix, desktop.nix
  # and shell/fish.nix (prompt) via `self.lib.theme`, so a retheme is an edit here only.
  # Earlier looks were tried in rice-preview.nix (`nix run .#rice-<name>`).
  #
  # Catppuccin Mocha (https://catppuccin.com/palette), blue accent, pink as the second
  # colour, lavender highlights. Neovim uses the matching catppuccin colorscheme
  # (nixvim.nix). IoskeleyMono font.
  # Square corners, 2px borders, no blur or shadows.
  flake.lib.theme = {
    # IoskeleyMono (features/fonts/ioskeley.nix): a free Iosevka build styled after
    # Berkeley Mono. A vector font, so any size renders cleanly; no pixel grid to respect.
    # (Was GohuFont 14, a bitmap font that was only crisp at 14pt or 21pt on this display.)
    font = "IoskeleyMonoTerm Nerd Font Mono";
    fontSize = 15;

    # Slots mapped onto Catppuccin Mocha's named colours (shown on the right).
    colors = {
      bg = "#1e1e2e"; # base
      surface = "#181825"; # mantle: bars, panels
      surfaceVariant = "#313244"; # surface0: raised boxes, selections
      outline = "#45475a"; # surface1
      fg = "#cdd6f4"; # text
      muted = "#7f849c"; # overlay1
      accent = "#89b4fa"; # blue: focus, cursor, active workspace, directory
      secondary = "#f5c2e7"; # pink: hostname, clock, git branch
      tertiary = "#b4befe"; # lavender: username
      error = "#f38ba8"; # red
      inactiveBorder = "#313244"; # surface0
    };

    # The terminal's 16 ANSI colours (normal 0-7, then bright 8-15), as in Catppuccin's
    # official Mocha terminal ports.
    palette = [
      "#45475a" # black: surface1
      "#f38ba8" # red
      "#a6e3a1" # green
      "#f9e2af" # yellow
      "#89b4fa" # blue
      "#f5c2e7" # magenta: pink
      "#94e2d5" # cyan: teal
      "#bac2de" # white: subtext1
      "#585b70" # surface2
      "#f38ba8"
      "#a6e3a1"
      "#f9e2af"
      "#89b4fa"
      "#f5c2e7"
      "#94e2d5"
      "#a6adc8" # subtext0
    ];
  };
}
