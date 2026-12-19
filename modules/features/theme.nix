{ ... }:
{
  # The rice: one palette + font, read by niri.nix, noctalia.nix, ghostty.nix, desktop.nix
  # and shell/fish.nix (prompt) via `self.lib.theme`, so a retheme is an edit here only.
  # Earlier looks were tried in rice-preview.nix (`nix run .#rice-<name>`).
  #
  # Rosé Pine Moon (https://rosepinetheme.com/palette): iris (purple) for focus, love
  # (pink) as the second colour, rose for highlights. Neovim uses the matching rose-pine
  # colorscheme (nixvim.nix). IoskeleyMono font.
  # Square corners, 2px borders, no blur or shadows.
  flake.lib.theme = {
    # IoskeleyMono (features/fonts/ioskeley.nix): a free Iosevka build styled after
    # Berkeley Mono. A vector font, so any size renders cleanly; no pixel grid to respect.
    # (Was GohuFont 14, a bitmap font that was only crisp at 14pt or 21pt on this display.)
    font = "IoskeleyMonoTerm Nerd Font Mono";
    fontSize = 15;

    # Slots mapped onto Rosé Pine Moon's named colours (shown on the right).
    colors = {
      bg = "#232136"; # base
      surface = "#2a273f"; # surface: bars, panels
      surfaceVariant = "#393552"; # overlay: raised boxes, selections
      outline = "#44415a"; # highlight med
      fg = "#e0def4"; # text
      muted = "#6e6a86"; # muted
      accent = "#c4a7e7"; # iris: focus, cursor, active workspace, directory
      secondary = "#eb6f92"; # love: hostname, clock, git branch
      tertiary = "#ea9a97"; # rose: username
      error = "#eb6f92"; # love
      inactiveBorder = "#393552"; # overlay
    };

    # The terminal's 16 ANSI colours (normal 0-7, then bright 8-15), as in Rosé Pine's
    # official Moon terminal ports.
    palette = [
      "#393552" # black: overlay
      "#eb6f92" # red: love
      "#3e8fb0" # green: pine
      "#f6c177" # yellow: gold
      "#9ccfd8" # blue: foam
      "#c4a7e7" # magenta: iris
      "#ea9a97" # cyan: rose
      "#e0def4" # white: text
      "#6e6a86" # muted
      "#eb6f92"
      "#3e8fb0"
      "#f6c177"
      "#9ccfd8"
      "#c4a7e7"
      "#ea9a97"
      "#e0def4"
    ];
  };
}
