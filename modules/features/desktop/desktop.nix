{ self, ... }:
{
  # User side of the niri desktop. The shell (bar, launcher, notifications, lock, idle) is
  # noctalia, started by niri; this module adds the viewers and themes them to match
  # features/theme.nix.
  flake.homeManagerModules.desktop =
    { pkgs, ... }:
    let
      t = self.lib.theme;
      c = t.colors;
    in
    {
      # PDF viewer (Mod+P). Local files only arrive via ~/Sync.
      programs.zathura = {
        enable = true;
        options = {
          selection-clipboard = "clipboard";
          adjust-open = "width";
          font = "${t.font} ${toString t.fontSize}";
          default-bg = c.bg;
          default-fg = c.fg;
          statusbar-bg = c.bg1;
          statusbar-fg = c.fg;
          inputbar-bg = c.bg;
          inputbar-fg = c.yellow;
          notification-bg = c.bg1;
          notification-fg = c.fg;
          notification-error-bg = c.bg1;
          notification-error-fg = c.red;
          highlight-color = "rgba(250,189,47,0.35)"; # yellow, translucent
          highlight-active-color = "rgba(254,128,25,0.45)"; # orange
          completion-bg = c.bg1;
          completion-fg = c.fg;
          completion-highlight-bg = c.yellow;
          completion-highlight-fg = c.bg;
          recolor-lightcolor = c.bg;
          recolor-darkcolor = c.fg;
          recolor-keephue = true;
          # `Ctrl+R` toggles recolor: pages in the palette instead of white paper.
        };
      };

      # Blue-light filter on New York's sun: warm from sunset to sunrise, computed offline
      # from fixed coordinates (DST is handled by the system time zone, America/New_York).
      # Same settings as the old Plasma night light.
      #
      # gammastep rather than wlsunset or noctalia's own night light: noctalia's auto
      # schedule needs online geocoding plus weather (both off here), and on every start it
      # runs `pkill -x wlsunset`, which would kill a separately started wlsunset.
      services.gammastep = {
        enable = true;
        provider = "manual";
        latitude = 40.7128;
        longitude = -74.006;
        temperature = {
          day = 6500;
          night = 2700;
        };
        settings.general.fade = 1; # ease between day and night, no hard jump
      };

      home.packages = with pkgs; [
        imv # image viewer
        wl-clipboard
        xwayland-satellite # X11 apps under niri
      ];

      home.pointerCursor = {
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
        size = 24;
        gtk.enable = true;
      };
    };
}
