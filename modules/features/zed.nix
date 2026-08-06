{ ... }:
{
  flake.homeManagerModules.zed =
    { pkgs, ... }:
    {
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
    };
}
