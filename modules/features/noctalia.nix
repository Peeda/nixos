{ self, inputs, ... }:
{
  perSystem =
    {
      pkgs,
      lib,
      system,
      ...
    }:
    {
      # Noctalia (Quickshell) is the whole desktop shell: bar, launcher, notifications, OSD,
      # lock screen and idle handling. niri.nix starts it and binds keys to its IPC
      # (`noctalia-shell ipc call <target> <fn>`). A Wayland shell, so Linux-only; see the
      # guard rationale in niri.nix.
      #
      # Only `settings` is given, so the wrapper just points NOCTALIA_SETTINGS_FILE at a
      # store file: anything changed in noctalia's settings GUI is NOT saved (~ is wiped
      # anyway). Mirror changes here. Missing keys fall back to noctalia's defaults.
      packages = lib.optionalAttrs (lib.hasSuffix "-linux" system) {
        myNoctalia =
          let
            t = self.lib.theme;
          in
          inputs.wrapper-modules.wrappers.noctalia-shell.wrap {
            inherit pkgs;
            settings = {
              general = {
                # Square everything: the retro look.
                radiusRatio = 0;
                iRadiusRatio = 0;
                boxRadiusRatio = 0;
                screenRadiusRatio = 0;
                # Minimal motion: keep animations but make them twice as fast.
                animationSpeed = 2;
                lockScreenAnimations = false;
                enableShadows = false;
                enableBlurBehind = false;
                showChangelogOnStartup = false;
                telemetryEnabled = false;
                lockOnSuspend = true;
              };

              ui = {
                fontDefault = t.font;
                fontFixed = t.font;
                panelBackgroundOpacity = 1;
                boxBorderEnabled = true; # 1px outlines instead of shadows
                tooltipsEnabled = true;
              };

              colorSchemes = {
                predefinedScheme = t.noctaliaScheme;
                useWallpaperColors = false;
                darkMode = true;
                syncGsettings = true; # GTK apps (zathura, firefox chrome) follow dark mode
              };

              # A flat, full-width strip: no floating capsules, no rounded outer corners.
              bar = {
                position = "top";
                density = "compact";
                showCapsule = false;
                showOutline = false;
                outerCorners = false;
                backgroundOpacity = 1;
                marginVertical = 0;
                marginHorizontal = 0;
                widgets = {
                  left = [ { id = "Workspace"; } ];
                  center = [ { id = "Clock"; } ];
                  right = [
                    { id = "Network"; }
                    { id = "Volume"; }
                    { id = "Brightness"; }
                    { id = "Battery"; }
                    { id = "NotificationHistory"; }
                    { id = "ControlCenter"; }
                  ];
                };
              };

              # No wallpaper image: a solid bg-hard fill.
              wallpaper = {
                enabled = true;
                useSolidColor = true;
                solidColor = t.colors.bg;
                skipStartupTransition = true;
              };

              appLauncher = {
                terminalCommand = "ghostty -e";
                position = "center";
                showCategories = false;
              };

              dock.enabled = false;
              # The blue-light filter is gammastep (features/desktop/desktop.nix); keep
              # noctalia's wlsunset-based night light off so the two don't fight over gamma.
              nightLight.enabled = false;
              # No weather or geolocation lookups on a minimal box.
              location = {
                weatherEnabled = false;
                autoLocate = false;
              };

              # Replaces swayidle: lock after 10 min, screen off after 15.
              idle = {
                enabled = true;
                lockTimeout = 600;
                screenOffTimeout = 900;
              };
            };
          };
      };
    };
}
