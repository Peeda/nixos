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
      # niri is a Wayland compositor: Linux-only. Without this guard the attribute is
      # declared for every system in parts.nix (e.g. aarch64-linux is fine, but a future
      # darwin entry would not be) and `nix flake check` fails.
      #
      # Two subtleties in how the guard is written:
      #  - Gate on the `system` string, not `pkgs.stdenv.hostPlatform`. flake-parts derives
      #    `pkgs` from `config`, so deciding what this module defines based on `pkgs` is
      #    circular and evaluates to an infinite recursion.
      #  - Guard the inner attrset, not the module body. Returning a conditional top-level
      #    shape defeats flake-parts' static heuristic for `perSystem.formatter` and errors
      #    with "could not determine statically that no formatter is defined".
      packages = lib.optionalAttrs (lib.hasSuffix "-linux" system) {
        # The wrapper's config REPLACES niri's default config wholesale, so every bind you
        # want has to be listed here. Programs are referenced by absolute store path: the
        # session's PATH isn't guaranteed (the login shell is the --no-config fish wrapper).
        myNiri =
          let
            exe = lib.getExe;
            t = self.lib.theme;
            c = t.colors;
            # Bar, launcher, notifications, OSD, lock and idle all come from noctalia.
            noctalia = exe self.packages.${system}.myNoctalia;
            ipc = target: fn: { spawn = [ noctalia "ipc" "call" target fn ]; };
            # Media/brightness keys should keep working on the lock screen.
            whenLocked = action: _: {
              props.allow-when-locked = true;
              content = action;
            };
            # Mod+N -> workspace N, Mod+Shift+N -> move window to workspace N (as on Plasma).
            workspaceBinds = lib.mergeAttrsList (
              map (n: {
                "Mod+${toString n}".focus-workspace = n;
                "Mod+Shift+${toString n}".move-column-to-workspace = n;
              }) (lib.range 1 5)
            );
          in
          inputs.wrapper-modules.wrappers.niri.wrap {
            inherit pkgs;
            settings = {
              input = {
                # Every "Mod+…" bind below uses Alt instead of Super.
                mod-key = "Alt";
                keyboard.xkb = {
                  layout = "us, ua";
                  options = "caps:escape";
                };
                touchpad = {
                  tap = _: { };
                  natural-scroll = _: { };
                  dwt = _: { };
                };
              };

              # Framework 13 panel; matches the 1.5 Xwayland scale used under Plasma.
              outputs."eDP-1".scale = 1.5;

              spawn-at-startup = [ noctalia ];

              # The rice (palette/font: features/theme.nix). Square, flat, no shadows; a
              # 2px amber border marks focus instead of niri's glowing focus ring.
              layout = {
                gaps = 6;
                background-color = c.bg;
                focus-ring.off = _: { };
                border = {
                  width = 2;
                  active-color = c.yellow;
                  inactive-color = c.bg2;
                  urgent-color = c.red;
                };
                shadow.off = _: { };
                # New windows open full width; Mod+R cycles down through the presets.
                default-column-width.proportion = 1.0;
                preset-column-widths = [
                  { proportion = 0.33333; }
                  { proportion = 0.5; }
                  { proportion = 0.66667; }
                  { proportion = 1.0; }
                ];
              };

              # Minimal motion: short, plain easing; nothing springy; no workspace slide.
              animations = {
                workspace-switch.off = _: { };
                window-open = {
                  duration-ms = 120;
                  curve = "ease-out-quad";
                };
                window-close = {
                  duration-ms = 100;
                  curve = "ease-out-quad";
                };
                horizontal-view-movement = {
                  duration-ms = 140;
                  curve = "ease-out-cubic";
                };
                window-movement = {
                  duration-ms = 140;
                  curve = "ease-out-cubic";
                };
                window-resize = {
                  duration-ms = 120;
                  curve = "ease-out-cubic";
                };
                config-notification-open-close.off = _: { };
                screenshot-ui-open.off = _: { };
                overview-open-close = {
                  duration-ms = 150;
                  curve = "ease-out-cubic";
                };
              };

              cursor.xcursor-size = 24;
              prefer-no-csd = _: { };
              hotkey-overlay.skip-at-startup = _: { };

              binds = workspaceBinds // {
                "Mod+Shift+Slash".show-hotkey-overlay = _: { };

                # Launchers
                "Mod+Return".spawn = exe pkgs.ghostty;
                "Mod+Space" = ipc "launcher" "toggle";
                "Mod+B".spawn = exe self.packages.${system}.lockedFirefox;
                "Mod+P".spawn = exe pkgs.zathura;
                "Super+Alt+L" = ipc "lockScreen" "lock";
                "Mod+Escape" = ipc "sessionMenu" "toggle";
                "Mod+N" = ipc "notifications" "toggleHistory";

                # Windows
                "Mod+Shift+Q".close-window = _: { };
                "Mod+H".focus-column-left = _: { };
                "Mod+L".focus-column-right = _: { };
                "Mod+J".focus-window-or-workspace-down = _: { };
                "Mod+K".focus-window-or-workspace-up = _: { };
                "Mod+Left".focus-column-left = _: { };
                "Mod+Right".focus-column-right = _: { };
                "Mod+Down".focus-window-or-workspace-down = _: { };
                "Mod+Up".focus-window-or-workspace-up = _: { };
                "Mod+Ctrl+H".move-column-left = _: { };
                "Mod+Ctrl+L".move-column-right = _: { };
                "Mod+Ctrl+J".move-window-down-or-to-workspace-down = _: { };
                "Mod+Ctrl+K".move-window-up-or-to-workspace-up = _: { };
                "Mod+BracketLeft".consume-or-expel-window-left = _: { };
                "Mod+BracketRight".consume-or-expel-window-right = _: { };

                # Sizing
                "Mod+R".switch-preset-column-width = _: { };
                "Mod+F".maximize-column = _: { };
                "Mod+Shift+F".fullscreen-window = _: { };
                "Mod+C".center-column = _: { };
                "Mod+Minus".set-column-width = "-10%";
                "Mod+Equal".set-column-width = "+10%";
                "Mod+V".toggle-window-floating = _: { };
                "Mod+O".toggle-overview = _: { };

                # Screenshots (to clipboard + ~/Pictures/Screenshots)
                "Print".screenshot = _: { };
                "Ctrl+Print".screenshot-screen = _: { };
                "Alt+Print".screenshot-window = _: { };

                # Hardware keys
                # Through noctalia, so changes show its OSD.
                "XF86AudioRaiseVolume" = whenLocked (ipc "volume" "increase");
                "XF86AudioLowerVolume" = whenLocked (ipc "volume" "decrease");
                "XF86AudioMute" = whenLocked (ipc "volume" "muteOutput");
                "XF86AudioMicMute" = whenLocked (ipc "volume" "muteInput");
                "XF86MonBrightnessUp" = whenLocked (ipc "brightness" "increase");
                "XF86MonBrightnessDown" = whenLocked (ipc "brightness" "decrease");

                # Session
                "Mod+Shift+E".quit = _: { };
                "Mod+Shift+P".power-off-monitors = _: { };
              };
            };
          };
      };
    };
}
