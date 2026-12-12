{ self, ... }:
{
  flake.homeManagerModules.ghostty =
    { ... }:
    let
      t = self.lib.theme;
    in
    {
      programs.ghostty = {
        enable = true;
        settings = {
          theme = t.ghosttyTheme;
          font-family = t.font;
          font-size = t.fontSize;
          # Blocky retro cursor, no blinking.
          cursor-style = "block";
          cursor-style-blink = false;
          window-padding-x = 8;
          window-padding-y = 6;
          window-decoration = false;
          mouse-hide-while-typing = true;
          shell-integration-features = "ssh-env,ssh-terminfo";
        };
      };
    };
}
