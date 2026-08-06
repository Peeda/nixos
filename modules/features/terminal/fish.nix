{ self, inputs, ... }:
{
  flake.nixosModules.fish =
    { pkgs, ... }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      programs.fish.enable = true;
      users.users.peter.shell = pkgs.fish;

      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.users.peter = {
        programs.fish = {
          enable = true;
          shellAliases.ls = "eza --icons";
          shellAliases.gsw = "cd ~/Programming/gsw/";
          shellAliases.reu = "cd ~/Programming/reu-caar/plaidlaylib/";
          shellAliases.unlink = "trash-put --trash-dir ~/.local/share/clitrash";
          interactiveShellInit = ''
            set fish_greeting
            bind \cH 'backward-kill-word'
            krabby random 1-5 --no-gmax --no-regional
          '';
        };
        # TODO: move this out
        programs.direnv.enable = true;
        programs.direnv.nix-direnv.enable = true;
        programs.zed-editor = {
          enable = true;

          extensions = [ "clang" ];

          extraPackages = with pkgs; [
            clang-tools
          ];

          userSettings = {
            vim_mode = true;
            telemetry = {
              metrics = false;
            };
            relative_line_numbers = true;

            buffer_font_family = "JetBrainsMono Nerd Font";
            buffer_font_size = 16;

            ui_font_family = "JetBrainsMono Nerd Font";
            ui_font_size = 16;

            lsp = {
              clangd = {
                binary = {
                  path_lookup = true;
                };
              };
            };
          };

          userKeymaps = [
            {
              context = "VimControl && !menu";
              bindings = {
                "space /" = "editor::ToggleComments";
              };
            }
            {
              context = "Workspace || Editor";
              bindings = {
                "ctrl-/" = "workspace::ToggleBottomDock";
              };
            }
            {
              context = "VimControl && !menu";
              bindings = {
                "space r n" = "editor::Rename";
              };
            }
          ];

        };
        home.packages = with pkgs; [
          eza
          krabby
          lazygit
          vscode.fhs
          conda
          zip
          unzip
          powertop
          sysstat
          vim
          python3
          jetbrains-toolbox
          (texlive.combine { inherit (texlive) scheme-full enumitem libertine; })
          gcc
          just
          gnumake
          cmake
          liburing
          imhex
          trash-cli
          zulip
          blender
          libreoffice
          claude-code
          gdb
          obsidian
        ];
        home.stateVersion = "25.11";
      };
    };
}
