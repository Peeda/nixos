{ inputs, ... }:
{
  # Rice previews: each variant is a nested niri session (a window inside the running one)
  # with its own noctalia bar, ghostty and prompt. Nothing here touches the real desktop
  # (niri.nix / noctalia.nix / ghostty.nix / theme.nix); it's a scratchpad for trying
  # looks before porting the winner into theme.nix.
  #
  #   nix run .#rice-ink        # opens the preview as a window; close it with Mod+Shift+E
  #
  # The preview noctalia gets its own XDG cache/state/config dirs so it can't write into
  # the real instance's files, and its own fontconfig so fonts needn't be installed.
  perSystem =
    {
      pkgs,
      lib,
      system,
      self',
      ...
    }:
    let
      # 16 ANSI colours: normal 0-7 then bright 8-15.
      ansi = normal: bright: normal ++ bright;

      variants = {
        # Monochrome. Near-black, greys, one white accent; colour only where it carries
        # meaning (errors, git). Bar is the same colour as the wallpaper, so it reads as
        # text floating on the screen edge.
        ink = {
          uiFont = "Geist";
          monoFont = "Geist Mono";
          fontSize = 11;
          fontPkgs = [ pkgs.geist-font ];
          colors = {
            bg = "#0f0f0f";
            surface = "#0f0f0f";
            surfaceVariant = "#1c1c1c";
            outline = "#2c2c2c";
            fg = "#d4d4d4";
            muted = "#6e6e6e";
            accent = "#e8e8e8";
            secondary = "#9a9a9a";
            tertiary = "#7c7c7c";
            error = "#d48a8a";
          };
          palette =
            ansi
              [ "#1c1c1c" "#c48484" "#9fae90" "#c9bc90" "#8f9fb3" "#ab98a4" "#8fada9" "#c4c4c4" ]
              [ "#5a5a5a" "#d69a9a" "#b4c3a5" "#ddd1a6" "#a7b6c8" "#c0aeb9" "#a6c3bf" "#eeeeee" ];
          niri = {
            gaps = 18;
            border = 1;
            active = "#7a7a7a";
            inactive = "#1c1c1c";
            radius = 0;
          };
          noctalia = {
            radius = 0;
            bar = {
              barType = "simple";
              density = "compact";
              showCapsule = false;
              backgroundOpacity = 1;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "none";
                  pillSize = 0.45;
                  hideUnoccupied = false;
                }
              ];
              center = [ ];
              right = [
                {
                  id = "Network";
                  displayMode = "onhover";
                }
                {
                  id = "Battery";
                  displayMode = "icon-hover";
                }
                {
                  id = "Clock";
                  formatHorizontal = "ddd d  HH:mm";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 18;
            window-padding-y = 14;
            cursor-style = "bar";
          };
          starship = {
            format = "$directory$git_branch$git_status$line_break$character";
            directory = {
              style = "#d4d4d4";
              truncation_length = 3;
            };
            git_branch = {
              format = "[$branch]($style) ";
              style = "#6e6e6e";
            };
            git_status.style = "#d48a8a";
            character = {
              success_symbol = "[›](#e8e8e8)";
              error_symbol = "[›](#d48a8a)";
            };
          };
        };

        # Soft and floating. Muted Kanagawa Dragon colours, rounded corners, the bar as
        # separate floating capsules, a proportional UI font with a mono terminal.
        dusk = {
          uiFont = "Inter";
          monoFont = "JetBrains Mono";
          fontSize = 11;
          fontPkgs = [
            pkgs.inter
            pkgs.jetbrains-mono
          ];
          colors = {
            bg = "#181616";
            surface = "#1f1d1c";
            surfaceVariant = "#2a2827";
            outline = "#3a3836";
            fg = "#c5c9c5";
            muted = "#737c73";
            accent = "#8ba4b0";
            secondary = "#a292a3";
            tertiary = "#87a987";
            error = "#c4746e";
          };
          palette =
            ansi
              [ "#0d0c0c" "#c4746e" "#8a9a7b" "#c4b28a" "#8ba4b0" "#a292a3" "#8ea4a2" "#c8c093" ]
              [ "#a6a69c" "#e46876" "#87a987" "#e6c384" "#7fb4ca" "#938aa9" "#7aa89f" "#c5c9c5" ];
          niri = {
            gaps = 14;
            border = 2;
            active = "#8ba4b0";
            inactive = "#2a2827";
            radius = 10;
          };
          noctalia = {
            radius = 1;
            bar = {
              barType = "floating";
              density = "default";
              showCapsule = true;
              capsuleOpacity = 1;
              backgroundOpacity = 0;
              marginVertical = 8;
              marginHorizontal = 14;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "none";
                  pillSize = 0.6;
                }
              ];
              center = [
                {
                  id = "Clock";
                  formatHorizontal = "HH:mm";
                }
              ];
              right = [
                { id = "Volume"; }
                { id = "Network"; }
                {
                  id = "Battery";
                  displayMode = "graphic-clean";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 14;
            window-padding-y = 12;
            cursor-style = "bar";
          };
          starship = {
            format = "$directory$git_branch$git_status$fill$cmd_duration$line_break$character";
            fill.symbol = " ";
            directory = {
              style = "bold #8ba4b0";
              truncation_length = 3;
            };
            git_branch = {
              format = "[ $branch]($style) ";
              style = "#a292a3";
            };
            git_status.style = "#c4746e";
            cmd_duration.style = "#737c73";
            character = {
              success_symbol = "[❯](#87a987)";
              error_symbol = "[❯](#c4746e)";
            };
          };
        };

        # Light "paper": warm off-white, ink-dark text, one rust accent. The bar is a
        # thin frame around the whole screen (noctalia's "framed" type).
        paper = {
          uiFont = "IBM Plex Sans";
          monoFont = "IBM Plex Mono";
          fontSize = 11;
          fontPkgs = [ pkgs.ibm-plex ];
          light = true;
          colors = {
            bg = "#f3f0e9";
            surface = "#ebe7de";
            surfaceVariant = "#e0dbcf";
            outline = "#cbc4b6";
            fg = "#2a2826";
            muted = "#8a857c";
            accent = "#b4532a";
            secondary = "#3d5f87";
            tertiary = "#5f7a4f";
            error = "#b03a2e";
          };
          palette =
            ansi
              [ "#2a2826" "#b03a2e" "#5f7a4f" "#8f6416" "#3d5f87" "#8a4f7d" "#3f7a78" "#cbc4b6" ]
              [ "#8a857c" "#c85a48" "#76935f" "#a87a2a" "#5578a3" "#a26896" "#5a9592" "#e0dbcf" ];
          niri = {
            gaps = 12;
            border = 1;
            active = "#2a2826";
            inactive = "#cbc4b6";
            radius = 0;
          };
          noctalia = {
            radius = 0.5;
            bar = {
              barType = "framed";
              density = "compact";
              showCapsule = false;
              backgroundOpacity = 1;
              frameThickness = 8;
              frameRadius = 10;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "index";
                  pillSize = 0.6;
                }
              ];
              center = [
                {
                  id = "Clock";
                  formatHorizontal = "dddd, MMMM d · HH:mm";
                }
              ];
              right = [
                { id = "Network"; }
                { id = "Volume"; }
                {
                  id = "Battery";
                  displayMode = "graphic-clean";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 16;
            window-padding-y = 12;
            cursor-style = "block";
          };
          starship = {
            format = "$directory$git_branch$git_status $character";
            directory = {
              style = "bold #2a2826";
              truncation_length = 3;
            };
            git_branch = {
              format = "on [$branch]($style) ";
              style = "#3d5f87";
            };
            git_status.style = "#b03a2e";
            character = {
              success_symbol = "[→](#b4532a)";
              error_symbol = "[→](#b03a2e)";
            };
          };
        };

        # Retro: a single-colour amber phosphor monitor with the Departure Mono pixel font.
        # Everything is a shade of amber; square, flat, 2px borders, numbered workspaces.
        phosphor = {
          uiFont = "DepartureMono Nerd Font";
          monoFont = "DepartureMono Nerd Font";
          fontSize = 11;
          fontPkgs = [ pkgs.nerd-fonts.departure-mono ];
          colors = {
            bg = "#0d0a05";
            surface = "#120e06";
            surfaceVariant = "#21190a";
            outline = "#4a3812";
            fg = "#ffb000";
            muted = "#8f6a1f";
            accent = "#ffb000";
            secondary = "#d48f00";
            tertiary = "#ffd27a";
            error = "#ff6a3d";
          };
          palette =
            ansi
              [ "#21190a" "#ff8c42" "#ffb000" "#ffc94d" "#c98600" "#e09a3a" "#ffd27a" "#e0a830" ]
              [ "#6b4f1a" "#ffa060" "#ffc233" "#ffd980" "#e0a020" "#f0b060" "#ffe2a0" "#ffcf70" ];
          niri = {
            gaps = 6;
            border = 2;
            active = "#ffb000";
            inactive = "#3a2c0e";
            radius = 0;
          };
          noctalia = {
            radius = 0;
            bar = {
              barType = "simple";
              density = "compact";
              showCapsule = false;
              showOutline = false;
              backgroundOpacity = 1;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "index";
                  characterCount = 1;
                  fontWeight = "regular";
                }
              ];
              center = [
                {
                  id = "Clock";
                  formatHorizontal = "yyyy-MM-dd HH:mm:ss";
                }
              ];
              right = [
                {
                  id = "SystemMonitor";
                  showCpuTemp = false;
                }
                {
                  id = "Battery";
                  displayMode = "graphic";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 10;
            window-padding-y = 8;
            cursor-style = "block";
          };
          starship = {
            format = "$username@$hostname:$directory$git_branch$character";
            username = {
              show_always = true;
              format = "[$user](#ffd27a)";
            };
            hostname = {
              ssh_only = false;
              format = "[$hostname](#ffd27a)";
            };
            directory = {
              style = "#ffb000";
              format = "[$path]($style)";
            };
            git_branch = {
              format = " \\([$branch]($style)\\)";
              style = "#d48f00";
            };
            character = {
              success_symbol = "[\\$](#ffb000)";
              error_symbol = "[!](#ff6a3d)";
            };
          };
        };

        # Blue phosphor: phosphor's single-hue idea in electric blue on blue-black, with
        # the same pixel font. Only errors break the monochrome (hot pink).
        cobalt = {
          uiFont = "DepartureMono Nerd Font";
          monoFont = "DepartureMono Nerd Font";
          fontSize = 11;
          fontPkgs = [ pkgs.nerd-fonts.departure-mono ];
          colors = {
            bg = "#02040c";
            surface = "#040916";
            surfaceVariant = "#0b1834";
            outline = "#173a7a";
            fg = "#5aa2ff";
            muted = "#2d5ca8";
            accent = "#3d8bff";
            secondary = "#2f6fe0";
            tertiary = "#a8d0ff";
            error = "#ff4d7a";
          };
          palette =
            ansi
              [ "#0b1834" "#ff4d7a" "#3d8bff" "#7ab4ff" "#2f6fe0" "#5c8cff" "#a8d0ff" "#6aa6ff" ]
              [ "#21407e" "#ff7a9a" "#6aa8ff" "#a8d0ff" "#4d88ff" "#8aaaff" "#cfe5ff" "#cfe5ff" ];
          niri = {
            gaps = 6;
            border = 2;
            active = "#3d8bff";
            inactive = "#0f2248";
            radius = 0;
          };
          noctalia = {
            radius = 0;
            bar = {
              barType = "simple";
              density = "compact";
              showCapsule = false;
              backgroundOpacity = 1;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "index";
                  characterCount = 1;
                  fontWeight = "regular";
                }
              ];
              center = [
                {
                  id = "Clock";
                  formatHorizontal = "yyyy-MM-dd HH:mm:ss";
                }
              ];
              right = [
                {
                  id = "SystemMonitor";
                  showCpuTemp = false;
                }
                {
                  id = "Battery";
                  displayMode = "graphic";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 10;
            window-padding-y = 8;
            cursor-style = "block";
          };
          starship = {
            format = "$username@$hostname:$directory$git_branch$character";
            username = {
              show_always = true;
              format = "[$user](#a8d0ff)";
            };
            hostname = {
              ssh_only = false;
              format = "[$hostname](#a8d0ff)";
            };
            directory = {
              style = "#5aa2ff";
              format = "[$path]($style)";
            };
            git_branch = {
              format = " \\([$branch]($style)\\)";
              style = "#2f6fe0";
            };
            character = {
              success_symbol = "[\\$](#5aa2ff)";
              error_symbol = "[!](#ff4d7a)";
            };
          };
        };

        # Modern, not retro: pure black and pure white with one electric-blue accent, a
        # clean sans for the bar, and fully saturated ANSI colours in the terminal.
        ice = {
          uiFont = "Geist";
          monoFont = "Geist Mono";
          fontSize = 11;
          fontPkgs = [ pkgs.geist-font ];
          colors = {
            bg = "#000000";
            surface = "#000000";
            surfaceVariant = "#121212";
            outline = "#2a2a2a";
            fg = "#ffffff";
            muted = "#7a7a7a";
            accent = "#1f6fff";
            secondary = "#ffffff";
            tertiary = "#1f6fff";
            error = "#ff3030";
          };
          palette =
            ansi
              [ "#1a1a1a" "#ff3030" "#00e05a" "#ffd400" "#1f6fff" "#c040ff" "#00c8ff" "#e0e0e0" ]
              [ "#5a5a5a" "#ff6060" "#40ff80" "#ffe640" "#4d8dff" "#d070ff" "#40d8ff" "#ffffff" ];
          niri = {
            gaps = 10;
            border = 2;
            active = "#1f6fff";
            inactive = "#1a1a1a";
            radius = 0;
          };
          noctalia = {
            radius = 0;
            bar = {
              barType = "simple";
              density = "compact";
              showCapsule = false;
              backgroundOpacity = 1;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "none";
                  pillSize = 0.5;
                }
              ];
              center = [
                {
                  id = "Clock";
                  formatHorizontal = "HH:mm";
                }
              ];
              right = [
                { id = "Network"; }
                {
                  id = "Battery";
                  displayMode = "graphic-clean";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 14;
            window-padding-y = 10;
            cursor-style = "block";
          };
          starship = {
            format = "$directory$git_branch$git_status$character";
            directory = {
              style = "bold #ffffff";
              truncation_length = 3;
            };
            git_branch = {
              format = "[$branch]($style) ";
              style = "#1f6fff";
            };
            git_status.style = "#ff3030";
            character = {
              success_symbol = "[›](bold #1f6fff)";
              error_symbol = "[›](bold #ff3030)";
            };
          };
        };

        # Brutalist: black and white, signal red, thick borders, and the bar's widgets
        # as solid red blocks with black text.
        signal = {
          uiFont = "JetBrains Mono";
          monoFont = "JetBrains Mono";
          fontSize = 11;
          fontPkgs = [ pkgs.jetbrains-mono ];
          colors = {
            bg = "#0a0a0a";
            surface = "#0a0a0a";
            surfaceVariant = "#1c1c1c";
            outline = "#3a3a3a";
            fg = "#f2f2f2";
            muted = "#808080";
            accent = "#ff2b2b";
            secondary = "#f2f2f2";
            tertiary = "#ff2b2b";
            error = "#ffd000";
          };
          palette =
            ansi
              [ "#1c1c1c" "#ff2b2b" "#f2f2f2" "#ffd000" "#b0b0b0" "#ff2b2b" "#d0d0d0" "#d0d0d0" ]
              [ "#5a5a5a" "#ff5c5c" "#ffffff" "#ffe066" "#d0d0d0" "#ff5c5c" "#ffffff" "#ffffff" ];
          niri = {
            gaps = 4;
            border = 3;
            active = "#ff2b2b";
            inactive = "#262626";
            radius = 0;
          };
          noctalia = {
            radius = 0;
            bar = {
              barType = "simple";
              density = "compact";
              showCapsule = true;
              capsuleColorKey = "primary";
              capsuleOpacity = 1;
              backgroundOpacity = 1;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "index";
                  characterCount = 1;
                  focusedColor = "secondary";
                  occupiedColor = "secondary";
                  emptyColor = "secondary";
                }
              ];
              center = [
                {
                  id = "Clock";
                  formatHorizontal = "HH:mm";
                }
              ];
              right = [
                {
                  id = "Battery";
                  displayMode = "graphic";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 12;
            window-padding-y = 8;
            cursor-style = "block";
          };
          starship = {
            format = "$directory$git_branch$character";
            directory = {
              style = "bold #f2f2f2";
              truncation_length = 3;
            };
            git_branch = {
              format = "[$branch]($style) ";
              style = "#808080";
            };
            character = {
              success_symbol = "[■](#ff2b2b)";
              error_symbol = "[■](#ffd000)";
            };
          };
        };

        # Green phosphor with Terminus, the classic console bitmap font. The bar is a thin
        # green frame around the whole screen.
        acid = {
          uiFont = "Terminus (TTF)";
          monoFont = "Terminus (TTF)";
          fontSize = 12;
          fontPkgs = [ pkgs.terminus_font_ttf ];
          colors = {
            bg = "#010a04";
            surface = "#031208";
            surfaceVariant = "#0a2414";
            outline = "#16602e";
            fg = "#33ff66";
            muted = "#1f9c40";
            accent = "#33ff66";
            secondary = "#22cc55";
            tertiary = "#b0ffc4";
            error = "#ff5533";
          };
          palette =
            ansi
              [ "#0a2414" "#ff5533" "#33ff66" "#b8ff5c" "#22cc55" "#66ff99" "#b0ffc4" "#7dffa0" ]
              [ "#1a5a2e" "#ff7a5c" "#66ff8c" "#d4ff8c" "#44dd77" "#99ffbb" "#d8ffe2" "#d8ffe2" ];
          niri = {
            gaps = 6;
            border = 2;
            active = "#33ff66";
            inactive = "#0c3a1c";
            radius = 0;
          };
          noctalia = {
            radius = 0;
            bar = {
              barType = "framed";
              density = "compact";
              showCapsule = false;
              backgroundOpacity = 1;
              frameThickness = 6;
              frameRadius = 0;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "index";
                  characterCount = 1;
                  fontWeight = "regular";
                }
              ];
              center = [ ];
              right = [
                {
                  id = "SystemMonitor";
                  showCpuTemp = false;
                }
                {
                  id = "Battery";
                  displayMode = "graphic";
                }
                {
                  id = "Clock";
                  formatHorizontal = "HH:mm";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 10;
            window-padding-y = 8;
            cursor-style = "block";
          };
          starship = {
            format = "$directory$git_branch$character";
            directory = {
              style = "bold #33ff66";
              format = "[$path]($style)";
            };
            git_branch = {
              format = " [$branch]($style)";
              style = "#1f9c40";
            };
            character = {
              success_symbol = "[ >](bold #33ff66)";
              error_symbol = "[ >](bold #ff5533)";
            };
          };
        };

        # Oxocarbon (IBM Carbon colours, a long-running r/unixporn favourite): neutral
        # greys with hard pink and blue, IBM Plex, slightly rounded.
        oxocarbon = {
          uiFont = "IBM Plex Sans";
          monoFont = "IBM Plex Mono";
          fontSize = 11;
          fontPkgs = [ pkgs.ibm-plex ];
          colors = {
            bg = "#161616";
            surface = "#1c1c1c";
            surfaceVariant = "#262626";
            outline = "#393939";
            fg = "#f2f4f8";
            muted = "#8d8d8d";
            accent = "#ff7eb6";
            secondary = "#78a9ff";
            tertiary = "#3ddbd9";
            error = "#ee5396";
          };
          palette =
            ansi
              [ "#262626" "#ee5396" "#42be65" "#ffe97b" "#33b1ff" "#ff7eb6" "#3ddbd9" "#dde1e6" ]
              [ "#525252" "#ee5396" "#42be65" "#ffe97b" "#78a9ff" "#be95ff" "#08bdba" "#ffffff" ];
          niri = {
            gaps = 10;
            border = 2;
            active = "#ff7eb6";
            inactive = "#262626";
            radius = 4;
          };
          noctalia = {
            radius = 0.3;
            bar = {
              barType = "simple";
              density = "compact";
              showCapsule = true;
              capsuleOpacity = 1;
              backgroundOpacity = 1;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "index";
                  characterCount = 1;
                }
              ];
              center = [
                {
                  id = "Clock";
                  formatHorizontal = "ddd dd MMM  HH:mm";
                }
              ];
              right = [
                { id = "Network"; }
                { id = "Volume"; }
                {
                  id = "Battery";
                  displayMode = "graphic-clean";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 14;
            window-padding-y = 10;
            cursor-style = "block";
          };
          starship = {
            format = "$directory$git_branch$git_status$character";
            directory = {
              style = "bold #78a9ff";
              truncation_length = 3;
            };
            git_branch = {
              format = "[$branch]($style) ";
              style = "#ff7eb6";
            };
            git_status.style = "#ee5396";
            character = {
              success_symbol = "[❯](#3ddbd9)";
              error_symbol = "[❯](#ee5396)";
            };
          };
        };

        # Layout experiment: the bar as a thin vertical strip on the left edge, flush
        # windows, hazard yellow on near-black.
        hazard = {
          uiFont = "Fira Code";
          monoFont = "Fira Code";
          fontSize = 11;
          fontPkgs = [ pkgs.fira-code ];
          colors = {
            bg = "#0c0c0c";
            surface = "#121212";
            surfaceVariant = "#1e1e1e";
            outline = "#333333";
            fg = "#e8e8e8";
            muted = "#7a7a7a";
            accent = "#ffd000";
            secondary = "#e8e8e8";
            tertiary = "#ffd000";
            error = "#ff4040";
          };
          palette =
            ansi
              [ "#1e1e1e" "#ff4040" "#c8e000" "#ffd000" "#7aa7ff" "#ff8fd0" "#5fe0e0" "#d0d0d0" ]
              [ "#5a5a5a" "#ff6a6a" "#dcf040" "#ffe24d" "#9cbcff" "#ffb0de" "#8ff0f0" "#ffffff" ];
          niri = {
            gaps = 0;
            border = 2;
            active = "#ffd000";
            inactive = "#1e1e1e";
            radius = 0;
          };
          noctalia = {
            radius = 0;
            bar = {
              position = "left";
              barType = "simple";
              density = "compact";
              showCapsule = false;
              backgroundOpacity = 1;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "index";
                  characterCount = 1;
                }
              ];
              center = [ ];
              right = [
                {
                  id = "Battery";
                  displayMode = "graphic";
                }
                {
                  id = "Clock";
                  formatVertical = "HH mm";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 12;
            window-padding-y = 8;
            cursor-style = "block";
          };
          starship = {
            format = "$directory$git_branch$character";
            directory = {
              style = "bold #ffd000";
              truncation_length = 3;
            };
            git_branch = {
              format = "[$branch]($style) ";
              style = "#7a7a7a";
            };
            character = {
              success_symbol = "[▌](#ffd000)";
              error_symbol = "[▌](#ff4040)";
            };
          };
        };

        # Barless "zen": no bar at all (noctalia's auto-hide), wide gaps, rounded windows,
        # neon magenta and cyan on ink. Status lives in the prompt or on demand.
        neon = {
          uiFont = "Iosevka Nerd Font";
          monoFont = "Iosevka Nerd Font";
          fontSize = 12;
          fontPkgs = [ pkgs.nerd-fonts.iosevka ];
          colors = {
            bg = "#0a0a10";
            surface = "#101018";
            surfaceVariant = "#1a1a26";
            outline = "#2e2e44";
            fg = "#d6dcff";
            muted = "#6a6f99";
            accent = "#ff2e88";
            secondary = "#00e5ff";
            tertiary = "#b388ff";
            error = "#ff5555";
          };
          palette =
            ansi
              [ "#1a1a26" "#ff5555" "#2bff9a" "#ffe066" "#3d7bff" "#ff2e88" "#00e5ff" "#c8ccec" ]
              [ "#4a4f77" "#ff7a7a" "#6affb8" "#fff08c" "#6f9bff" "#ff6aa9" "#66f0ff" "#ffffff" ];
          niri = {
            gaps = 28;
            border = 2;
            active = "#ff2e88";
            inactive = "#1a1a26";
            radius = 12;
          };
          noctalia = {
            radius = 1;
            bar = {
              barType = "floating";
              displayMode = "auto_hide";
              density = "default";
              showCapsule = true;
              backgroundOpacity = 1;
            };
            widgets = {
              left = [ { id = "Workspace"; } ];
              center = [ { id = "Clock"; } ];
              right = [ { id = "Battery"; } ];
            };
          };
          ghostty = {
            window-padding-x = 18;
            window-padding-y = 14;
            cursor-style = "bar";
          };
          starship = {
            format = "$directory$git_branch$git_status$fill$time$line_break$character";
            fill.symbol = " ";
            time = {
              disabled = false;
              format = "[$time]($style)";
              style = "#6a6f99";
              time_format = "%H:%M";
            };
            directory = {
              style = "bold #00e5ff";
              truncation_length = 3;
            };
            git_branch = {
              format = "[$branch]($style) ";
              style = "#ff2e88";
            };
            git_status.style = "#ffe066";
            character = {
              success_symbol = "[λ](bold #ff2e88)";
              error_symbol = "[λ](bold #ff5555)";
            };
          };
        };

        # Blueprint: a blue *background* (not just accent) with white and cyan linework,
        # thin outlines everywhere and hollow bar capsules.
        blueprint = {
          uiFont = "Geist Mono";
          monoFont = "Geist Mono";
          fontSize = 11;
          fontPkgs = [ pkgs.geist-font ];
          colors = {
            bg = "#0b2350";
            surface = "#0b2350";
            surfaceVariant = "#123068";
            outline = "#5f86c8";
            fg = "#eaf2ff";
            muted = "#8fb0e6";
            accent = "#ffffff";
            secondary = "#7fd4ff";
            tertiary = "#7fd4ff";
            error = "#ff7a7a";
          };
          palette =
            ansi
              [ "#123068" "#ff7a7a" "#8affc1" "#ffe58a" "#7fd4ff" "#d4b0ff" "#a0f0ff" "#d6e4ff" ]
              [ "#4a6aa8" "#ff9e9e" "#b0ffd6" "#fff0b0" "#b0e6ff" "#e6ccff" "#ccf8ff" "#ffffff" ];
          niri = {
            gaps = 12;
            border = 1;
            active = "#ffffff";
            inactive = "#5f86c8";
            radius = 0;
          };
          noctalia = {
            radius = 0;
            bar = {
              barType = "simple";
              density = "compact";
              showCapsule = true;
              showOutline = true;
              capsuleOpacity = 0;
              backgroundOpacity = 1;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "index";
                  characterCount = 1;
                }
              ];
              center = [
                {
                  id = "Clock";
                  formatHorizontal = "HH:mm";
                }
              ];
              right = [
                { id = "Network"; }
                {
                  id = "Battery";
                  displayMode = "graphic-clean";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 14;
            window-padding-y = 10;
            cursor-style = "underline";
          };
          starship = {
            format = "$directory$git_branch$character";
            directory = {
              style = "#ffffff";
              truncation_length = 3;
            };
            git_branch = {
              format = "[$branch]($style) ";
              style = "#7fd4ff";
            };
            character = {
              success_symbol = "[//](#7fd4ff)";
              error_symbol = "[//](#ff7a7a)";
            };
          };
        };
      };

      # Blue-based, dark, hard-colour looks that differ from each other only in palette and
      # font. They share the real desktop's layout (cobalt bar, 2px borders, 6px gaps) and
      # the real prompt from shell/fish.nix, recoloured, so they show what the switch
      # would actually look like. `colors.secondary` is the second hue next to the blue.
      nixosLogo = "${builtins.fromJSON ''"\uf313"''} ";
      realPrompt = c: {
        format = "$os$username$hostname$directory$rust$fill$cmd_duration $time$line_break$character";
        os = {
          disabled = false;
          style = "bold ${c.accent}";
          symbols.NixOS = nixosLogo;
        };
        fill.symbol = " ";
        username = {
          show_always = true;
          disabled = false;
          style_user = "${c.tertiary} bold";
          format = ''[\[](${c.accent})[$user]($style)[@](${c.muted})'';
        };
        hostname = {
          ssh_only = false;
          style = "${c.secondary} bold";
          format = ''[computer]($style)[\]](${c.accent}) [taking a gander at ](${c.fg})'';
        };
        directory = {
          style = "${c.accent} bold underline";
          truncation_length = 2;
        };
        git_branch = {
          format = ''\[[$branch]($style)\]'';
          style = "bold ${c.secondary}";
        };
        git_status = {
          format = ''([\[$all_status$ahead_behind\]]($style))'';
          style = "bold ${c.error}";
        };
        cmd_duration.style = c.muted;
        character = {
          success_symbol = "[❯](bold ${c.accent})";
          error_symbol = "[❯](bold ${c.error})";
        };
      };
      mkBlue =
        {
          font,
          fontPkgs,
          fontSize ? 11,
          colors,
          palette,
        }:
        {
          uiFont = font;
          monoFont = font;
          inherit fontSize fontPkgs palette;
          colors = colors;
          niri = {
            gaps = 6;
            border = 2;
            active = colors.accent;
            inactive = colors.inactiveBorder;
            radius = 0;
          };
          noctalia = {
            radius = 0;
            bar = {
              barType = "simple";
              density = "compact";
              showCapsule = false;
              backgroundOpacity = 1;
            };
            widgets = {
              left = [
                {
                  id = "Workspace";
                  labelMode = "index";
                  characterCount = 1;
                  fontWeight = "regular";
                }
              ];
              center = [
                {
                  id = "Clock";
                  formatHorizontal = "yyyy-MM-dd HH:mm:ss";
                  clockColor = "secondary";
                }
              ];
              right = [
                {
                  id = "SystemMonitor";
                  showCpuTemp = false;
                }
                { id = "Network"; }
                { id = "Volume"; }
                {
                  id = "Battery";
                  displayMode = "graphic";
                }
              ];
            };
          };
          ghostty = {
            window-padding-x = 10;
            window-padding-y = 8;
            cursor-style = "block";
          };
          starship = realPrompt colors;
        };

      blueVariants = {
        # Blue + hard orange (complementary). Departure Mono, as now.
        ember = mkBlue {
          font = "DepartureMono Nerd Font";
          fontPkgs = [ pkgs.nerd-fonts.departure-mono ];
          colors = {
            bg = "#03060f";
            surface = "#060b19";
            surfaceVariant = "#0e1c3a";
            outline = "#1d3f80";
            fg = "#cfe0ff";
            muted = "#5677b0";
            accent = "#2f7dff";
            secondary = "#ff7a1a";
            tertiary = "#ffb366";
            error = "#ff3b3b";
            inactiveBorder = "#10234a";
          };
          palette =
            ansi
              [ "#0e1c3a" "#ff3b3b" "#3dd68c" "#ff9f1a" "#2f7dff" "#b26bff" "#33c3ff" "#cfe0ff" ]
              [ "#2a4478" "#ff6b6b" "#6ff0b0" "#ffc266" "#6aa3ff" "#cc99ff" "#7ad7ff" "#ffffff" ];
        };

        # Blue + electric lime and cyan. Monaspace Krypton (mechanical, squared-off).
        volt = mkBlue {
          font = "Monaspace Krypton";
          fontPkgs = [ pkgs.monaspace ];
          colors = {
            bg = "#000510";
            surface = "#020a1a";
            surfaceVariant = "#0a1a3a";
            outline = "#1a3a7a";
            fg = "#e6eeff";
            muted = "#5a74a8";
            accent = "#1e6bff";
            secondary = "#d4ff00";
            tertiary = "#00e5ff";
            error = "#ff2d55";
            inactiveBorder = "#0c1f45";
          };
          palette =
            ansi
              [ "#0a1a3a" "#ff2d55" "#b8f400" "#ffe600" "#1e6bff" "#a259ff" "#00e5ff" "#d6e2ff" ]
              [ "#29457e" "#ff5c7c" "#d4ff00" "#fff04d" "#5c94ff" "#c08cff" "#5cefff" "#ffffff" ];
        };

        # Blue + hot pink + white. Commit Mono (neutral, clean grotesque mono).
        sakura = mkBlue {
          font = "CommitMono";
          fontPkgs = [ pkgs.commit-mono ];
          colors = {
            bg = "#05060d";
            surface = "#0a0c18";
            surfaceVariant = "#141a33";
            outline = "#2a3566";
            fg = "#eef2ff";
            muted = "#6c78a8";
            accent = "#3a6dff";
            secondary = "#ff3d9a";
            tertiary = "#ffffff";
            error = "#ff3d5a";
            inactiveBorder = "#151d3d";
          };
          palette =
            ansi
              [ "#141a33" "#ff3d5a" "#4de0a0" "#ffd23d" "#3a6dff" "#ff3d9a" "#3dd2ff" "#dfe4f5" ]
              [ "#34406e" "#ff6b82" "#7aeec0" "#ffe27a" "#7095ff" "#ff79b8" "#7ae0ff" "#ffffff" ];
        };

        # Blue UI, fully saturated rainbow terminal (ice's colours on navy). Iosevka.
        spectrum = mkBlue {
          font = "Iosevka Nerd Font";
          fontPkgs = [ pkgs.nerd-fonts.iosevka ];
          fontSize = 12;
          colors = {
            bg = "#070b1a";
            surface = "#0b1124";
            surfaceVariant = "#142045";
            outline = "#26408a";
            fg = "#dbe6ff";
            muted = "#6a80b8";
            accent = "#3b82ff";
            secondary = "#ffd400";
            tertiary = "#00e0a0";
            error = "#ff3030";
            inactiveBorder = "#16244d";
          };
          palette =
            ansi
              [ "#142045" "#ff3030" "#00e05a" "#ffd400" "#3b82ff" "#d040ff" "#00d0ff" "#dbe6ff" ]
              [ "#3a508f" "#ff6060" "#40ff88" "#ffe640" "#6fa3ff" "#e080ff" "#50e0ff" "#ffffff" ];
        };

        # Blue + aqua + mint, all cool hues. Maple Mono (rounded, a unixporn favourite).
        lagoon = mkBlue {
          font = "Maple Mono";
          fontPkgs = [ pkgs.maple-mono.truetype ];
          colors = {
            bg = "#00070d";
            surface = "#020d18";
            surfaceVariant = "#082238";
            outline = "#12477a";
            fg = "#d0f4ff";
            muted = "#4f86a8";
            accent = "#0091ff";
            secondary = "#00f0d0";
            tertiary = "#8aff80";
            error = "#ff4f6d";
            inactiveBorder = "#0a2a45";
          };
          palette =
            ansi
              [ "#082238" "#ff4f6d" "#3dff9a" "#f5e94a" "#0091ff" "#8f7aff" "#00f0d0" "#c8eaff" ]
              [ "#1f4f78" "#ff7a92" "#8aff80" "#fff280" "#4fb2ff" "#b3a3ff" "#66fff0" "#ffffff" ];
        };

        # Blue + racing red + white. Martian Mono (wide, technical).
        redline = mkBlue {
          font = "Martian Mono";
          fontPkgs = [ pkgs.martian-mono ];
          fontSize = 10;
          colors = {
            bg = "#04050a";
            surface = "#080a14";
            surfaceVariant = "#121830";
            outline = "#263266";
            fg = "#f0f3ff";
            muted = "#7380b0";
            accent = "#2255ff";
            secondary = "#ff2a2a";
            tertiary = "#ffffff";
            error = "#ffb000";
            inactiveBorder = "#141b3a";
          };
          palette =
            ansi
              [ "#121830" "#ff2a2a" "#34d399" "#ffb000" "#2255ff" "#c04dff" "#36bfff" "#e3e7f5" ]
              [ "#2f3a6e" "#ff5c5c" "#6ee7b7" "#ffc94d" "#5a82ff" "#d68aff" "#79d4ff" "#ffffff" ];
        };
      };

      # sakura's colours with different fonts. Bitmap/pixel fonts are sized so their pixel
      # grid lands on whole device pixels at the laptop's 1.5 scale (1pt = 2 device px
      # there): e.g. a 12x24 font at 12pt draws 24px glyphs, exactly its native size.
      fontVariants =
        lib.mapAttrs
          (
            _: f:
            mkBlue (
              f
              // {
                inherit (blueVariants.sakura) colors palette;
              }
            )
          )
          {
            # Bitmap / pixel
            sakura-cozette = {
              font = "CozetteVector"; # vector outlines of the 13px bitmap font
              fontPkgs = [ pkgs.cozette ];
              fontSize = 13; # 26px = 2x its grid
            };
            sakura-terminus = {
              font = "Terminus (TTF)";
              fontPkgs = [ pkgs.terminus_font_ttf ];
              fontSize = 11; # 22px: one of the TTF's embedded bitmap sizes
            };
            sakura-gohu = {
              font = "GohuFont 11 Nerd Font";
              fontPkgs = [ pkgs.nerd-fonts.gohufont ];
              fontSize = 11; # 22px = 2x its 11px grid
            };
            sakura-spleen = {
              font = "Spleen 12x24";
              fontPkgs = [ pkgs.spleen ];
              fontSize = 12; # 24px = its native 12x24 cell
            };
            sakura-scientifica = {
              font = "scientifica";
              fontPkgs = [ pkgs.scientifica ];
              fontSize = 11; # 22px = 2x its 11px grid
            };
            # Vector
            sakura-victor = {
              font = "Victor Mono";
              fontPkgs = [ pkgs.victor-mono ];
              fontSize = 11;
            };
            sakura-fantasque = {
              font = "Fantasque Sans Mono";
              fontPkgs = [ pkgs.fantasque-sans-mono ];
              fontSize = 12;
            };
            sakura-intel = {
              font = "Intel One Mono";
              fontPkgs = [ pkgs.intel-one-mono ];
              fontSize = 11;
            };
          };

      # A simple CRT shader for ghostty: scanlines plus a little phosphor bloom.
      crtShader = pkgs.writeText "crt.glsl" ''
        void mainImage(out vec4 fragColor, in vec2 fragCoord) {
          vec2 uv = fragCoord / iResolution.xy;
          vec4 c = texture(iChannel0, uv);
          vec4 bloom = vec4(0.0);
          for (int i = -2; i <= 2; i++)
            for (int j = -2; j <= 2; j++)
              bloom += texture(iChannel0, uv + vec2(i, j) * 2.0 / iResolution.xy);
          c.rgb += (bloom.rgb / 25.0) * 0.45;
          c.rgb *= 0.82 + 0.18 * sin(fragCoord.y * 1.5708);
          fragColor = vec4(c.rgb, 1.0);
        }
      '';

      # cobalt with the CRT shader in the terminal.
      allVariants = variants // blueVariants // fontVariants // {
        cobalt-crt = variants.cobalt // {
          ghostty = variants.cobalt.ghostty // {
            custom-shader = "${crtShader}";
          };
        };
      };

      mkPreview =
        name: v:
        let
          c = v.colors;
          light = v.light or false;

          fontsConf = pkgs.makeFontsConf {
            fontDirectories = v.fontPkgs ++ [
              pkgs.dejavu_fonts
              pkgs.noto-fonts-color-emoji
            ];
          };

          starshipConfig = (pkgs.formats.toml { }).generate "starship-${name}.toml" v.starship;

          ghosttyConfig = pkgs.writeText "ghostty-${name}" (
            lib.generators.toKeyValue { listsAsDuplicateKeys = true; } (
              {
                font-family = v.monoFont;
                font-size = v.fontSize;
                background = c.bg;
                foreground = c.fg;
                cursor-color = c.accent;
                selection-background = c.surfaceVariant;
                selection-foreground = c.fg;
                palette = lib.imap0 (i: col: "${toString i}=${col}") v.palette;
                cursor-style-blink = false;
                window-decoration = false;
                gtk-single-instance = false;
                mouse-hide-while-typing = true;
              }
              // v.ghostty
            )
          );

          # A terminal running the real shell (features/shell/fish.nix) with this variant's
          # prompt swapped in. `ff` is a short fastfetch for screenshots.
          fastfetch = "${lib.getExe pkgs.fastfetch} --logo nixos_small -s title:separator:os:kernel:uptime:wm:terminal:memory:battery:break:colors";
          # `input` is typed into the shell at startup (ghostty's `input` option), so the
          # screenshot shows real prompts and commands. It starts with `clear` because fish
          # doesn't draw its very first prompt until it gets a keypress.
          term =
            input:
            [
              (lib.getExe pkgs.ghostty)
              "--config-default-files=false"
              "--config-file=${ghosttyConfig}"
            ]
            ++ lib.optional (input != "") "--input=raw:clear\\n${input}"
            ++ [
              "-e"
              (lib.getExe self'.packages.shell)
              "-C"
              "set -gx STARSHIP_CONFIG ${starshipConfig}; set -gx GIT_PAGER cat; cd ~/Sync/nixos; function ff; ${fastfetch}; end"
            ];

          noctalia = inputs.wrapper-modules.wrappers.noctalia-shell.wrap {
            inherit pkgs;
            colors = {
              mPrimary = c.accent;
              mOnPrimary = c.bg;
              mSecondary = c.secondary;
              mOnSecondary = c.bg;
              mTertiary = c.tertiary;
              mOnTertiary = c.bg;
              mError = c.error;
              mOnError = c.bg;
              mSurface = c.surface;
              mOnSurface = c.fg;
              mSurfaceVariant = c.surfaceVariant;
              mOnSurfaceVariant = c.muted;
              mOutline = c.outline;
              mShadow = "#000000";
              mHover = c.accent;
              mOnHover = c.bg;
            };
            settings = {
              # Without this noctalia treats the file as version 0 and re-runs every
              # migration at startup; Migration45 then resets bar.barType to "simple".
              settingsVersion = 59;
              general = {
                radiusRatio = v.noctalia.radius;
                iRadiusRatio = v.noctalia.radius;
                boxRadiusRatio = v.noctalia.radius;
                screenRadiusRatio = v.noctalia.radius;
                animationSpeed = 2;
                enableShadows = false;
                enableBlurBehind = false;
                showChangelogOnStartup = false;
                telemetryEnabled = false;
                lockOnSuspend = false;
              };
              ui = {
                fontDefault = v.uiFont;
                fontFixed = v.monoFont;
                panelBackgroundOpacity = 1;
                boxBorderEnabled = true;
              };
              colorSchemes = {
                # Empty, so noctalia uses colors.json above instead of a built-in scheme.
                predefinedScheme = "";
                useWallpaperColors = false;
                darkMode = !light;
                # Must not flip the real desktop's GTK dark mode.
                syncGsettings = false;
              };
              bar = {
                position = "top";
                outerCorners = false;
              }
              // v.noctalia.bar
              // {
                inherit (v.noctalia) widgets;
              };
              wallpaper = {
                enabled = true;
                useSolidColor = true;
                solidColor = c.bg;
                skipStartupTransition = true;
              };
              dock.enabled = false;
              nightLight.enabled = false;
              location = {
                weatherEnabled = false;
                autoLocate = false;
              };
              idle.enabled = false;
            };
          };

          niri = inputs.wrapper-modules.wrappers.niri.wrap {
            inherit pkgs;
            settings = {
              # The nested session's output, at the laptop's scale.
              outputs."winit".scale = 1.5;
              spawn-at-startup = [
                [
                  "${pkgs.bash}/bin/sh"
                  "-c"
                  ''echo "$WAYLAND_DISPLAY" > "$RICE_DIR/display"''
                ]
                (lib.getExe noctalia)
                (term "ff\\n")
                (term "ls\\ngit log --oneline -6\\n")
              ];
              layout = {
                inherit (v.niri) gaps;
                background-color = c.bg;
                focus-ring.off = _: { };
                border = {
                  width = v.niri.border;
                  active-color = v.niri.active;
                  inactive-color = v.niri.inactive;
                  urgent-color = c.error;
                };
                shadow.off = _: { };
                default-column-width.proportion = 0.5;
              };
              window-rules = lib.optional (v.niri.radius > 0) {
                geometry-corner-radius = v.niri.radius;
                clip-to-geometry = true;
              };
              prefer-no-csd = _: { };
              hotkey-overlay.skip-at-startup = _: { };
              binds = {
                "Mod+Shift+E".quit = _: { props.skip-confirmation = true; };
                "Mod+Return".spawn = term "";
                "Mod+Space".spawn = [
                  (lib.getExe noctalia)
                  "ipc"
                  "call"
                  "launcher"
                  "toggle"
                ];
                "Mod+H".focus-column-left = _: { };
                "Mod+L".focus-column-right = _: { };
              };
            };
          };
        in
        pkgs.writeShellScriptBin "rice-${name}" ''
          export RICE_DIR="''${RICE_DIR:-/tmp/rice-preview/${name}}"
          rm -rf "$RICE_DIR"
          mkdir -p "$RICE_DIR"/{cache/noctalia,state,config}
          # A blank lastSeenVersion makes noctalia show its first-run privacy/changelog popup.
          echo '{"changelogState":{"lastSeenVersion":"v${pkgs.noctalia-shell.version}"}}' \
            > "$RICE_DIR/cache/noctalia/shell-state.json"
          export XDG_CACHE_HOME="$RICE_DIR/cache"
          export XDG_STATE_HOME="$RICE_DIR/state"
          export XDG_CONFIG_HOME="$RICE_DIR/config"
          export FONTCONFIG_FILE=${fontsConf}
          unset NIRI_SOCKET
          exec ${lib.getExe niri}
        '';
    in
    {
      packages = lib.optionalAttrs (lib.hasSuffix "-linux" system) (
        lib.mapAttrs' (name: v: lib.nameValuePair "rice-${name}" (mkPreview name v)) allVariants
      );
    };
}
