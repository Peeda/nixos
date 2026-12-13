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
      # PDF viewer. Local files only arrive via ~/Sync.
      programs.zathura = {
        enable = true;
        options = {
          selection-clipboard = "clipboard";
          adjust-open = "width";
          font = "${t.font} ${toString t.fontSize}";
          default-bg = c.bg;
          default-fg = c.fg;
          statusbar-bg = c.surface;
          statusbar-fg = c.fg;
          inputbar-bg = c.bg;
          inputbar-fg = c.tertiary;
          notification-bg = c.surface;
          notification-fg = c.fg;
          notification-error-bg = c.surface;
          notification-error-fg = c.error;
          highlight-color = "rgba(58,109,255,0.35)"; # accent (blue), translucent
          highlight-active-color = "rgba(255,61,154,0.45)"; # secondary (pink)
          completion-bg = c.surface;
          completion-fg = c.fg;
          completion-highlight-bg = c.accent;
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
