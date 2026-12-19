{ self, ... }:
{
  flake.homeManagerModules.ghostty =
    { ... }:
    let
      t = self.lib.theme;
      c = t.colors;
    in
    {
      programs.ghostty = {
        enable = true;
        settings = {
          # Palette from features/theme.nix rather than a built-in ghostty theme.
          background = c.bg;
          foreground = c.fg;
          cursor-color = c.accent;
          selection-background = c.surfaceVariant;
          selection-foreground = c.fg;
          palette = builtins.genList (i: "${toString i}=${builtins.elemAt t.palette i}") 16;
          font-family = t.font;
          font-size = 14; # one below the theme's fontSize (still used by zathura)
          # Blocky retro cursor, no blinking.
          cursor-style = "block";
          cursor-style-blink = false;
          window-padding-x = 10;
          window-padding-y = 8;
          window-decoration = false;
          mouse-hide-while-typing = true;
          shell-integration-features = "ssh-env,ssh-terminfo";
        };
      };
    };
}
