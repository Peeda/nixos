{ ... }:
{
  flake.homeManagerModules.zed =
    { pkgs, ... }:
    {
      programs.zed-editor = {
        enable = true;

        extensions = [
          "clang"
          "typst"
        ];

        extraPackages = with pkgs; [
          clang-tools
          # The typst extension calls `worktree.which("tinymist")` before falling back
          # to downloading a release binary, so putting it on Zed's PATH keeps the LSP
          # coming from nixpkgs.
          tinymist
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

            tinymist = {
              # Forwarded verbatim as LSP initialization options. Zed has no embedded
              # browser, so tinymist's background preview server (127.0.0.1:23635) is
              # the live-preview route; it follows whichever file is focused.
              initialization_options = {
                preview.background.enabled = true;
              };
              # Forwarded as workspace configuration.
              settings = {
                exportPdf = "onSave";
                # tinymist's default template: <root>/<dir relative to root>/<stem>.pdf,
                # i.e. next to the .typ source with the same name.
                outputPath = "$root/$dir/$name";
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
          {
            # Spawns the typst extension's built-in task, which is
            # `xdg-open http://127.0.0.1:23635/` (declared reveal: never / hide: always,
            # so no terminal panel appears). Only resolves in a Typst buffer.
            context = "VimControl && !menu";
            bindings = {
              "space t p" = [
                "task::Spawn"
                { task_name = "Typst: Open Preview"; }
              ];
            };
          }
        ];
      };
    };
}
