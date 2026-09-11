{ ... }:
{
  flake.homeManagerModules.zed =
    { pkgs, ... }:
    {
      programs.zed-editor = {
        enable = true;

        # Zed's HM module otherwise merges into the live files on activation
        # (jq `$dynamic * $static` / `$dynamic + $static`), so settings and bindings
        # removed here never disappear from ~/.config/zed. Linking them read-only from
        # the store makes this file the whole truth — at the cost of Zed no longer
        # being able to write them itself, so mirror UI changes back here.
        mutableUserSettings = false;
        mutableUserKeymaps = false;
        mutableUserTasks = false;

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

          agent.default_model = {
            provider = "zed.dev";
            model = "claude-sonnet-4-5";
          };

          # "subtle": only preview edit predictions inline while holding alt, instead of
          # the default "eager" mode that shows them whenever no LSP completion is open.
          edit_predictions.mode = "subtle";

          relative_line_numbers = "enabled";

          buffer_font_family = "JetBrainsMono Nerd Font";
          buffer_font_size = 14;

          ui_font_family = "JetBrainsMono Nerd Font";
          ui_font_size = 14;

          lsp = {
            clangd = {
              binary = {
                ignore_system_version = false;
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

        userTasks = [
          {
            label = "Typst Preview";
            # The typst extension ships its own "Typst: Open Preview" task, but that one
            # hardcodes `xdg-open`, which doesn't exist on macOS. Extension tasks aren't
            # editable, so define ours and bind to it instead. tinymist's background
            # preview server (127.0.0.1:23635, enabled by initialization_options above)
            # is identical either way — only the opener differs.
            command = if pkgs.stdenv.hostPlatform.isDarwin then "open" else "xdg-open";
            args = [ "http://127.0.0.1:23635/" ];
            reveal = "never";
            hide = "always";
          }
        ];

        userKeymaps = [
          {
            context = "VimControl && !menu";
            bindings = {
              "ctrl-/" = "editor::ToggleComments";
            };
          }
          {
            # Zed's default keymap binds ctrl-; to editor::ToggleLineNumbers under
            # context "Editor". Ties are broken by context depth, so binding under
            # "Workspace" alone would sit shallower than that default and lose whenever an
            # editor has focus; the `|| Editor` matches at the same node and wins because
            # the user keymap loads last. "Workspace" still covers the dock/terminal, so
            # the same key toggles it back off.
            context = "Workspace || Editor";
            bindings = {
              "ctrl-;" = "workspace::ToggleBottomDock";
            };
          }
          {
            context = "VimControl && !menu";
            bindings = {
              "space r n" = "editor::Rename";
            };
          }
          {
            # Ctrl+Backspace / Ctrl+Delete to kill a word, matching fish (`bind \cH`) and
            # nixvim (`<C-BS>`).
            #
            # On Linux this is an exact no-op: Zed's default-linux.json already binds both
            # keys to these same actions under this same "Editor" context, so redefining
            # them changes nothing. It's default-macos.json that lacks them — it only
            # offers alt-backspace / ctrl-w / alt-delete.
            #
            # "Editor" specifically, and not a broader context: ctrl-backspace is bound to
            # destructive actions elsewhere (project_panel::Delete, git::RestoreFile,
            # collab_panel::Remove) and to terminal word-kill in the Terminal context.
            # A shallower context would shadow those.
            context = "Editor";
            bindings = {
              "ctrl-backspace" = [
                "editor::DeleteToPreviousWordStart"
                {
                  ignore_newlines = false;
                  ignore_brackets = false;
                }
              ];
              "ctrl-delete" = [
                "editor::DeleteToNextWordEnd"
                {
                  ignore_newlines = false;
                  ignore_brackets = false;
                }
              ];
            };
          }
          {
            # Spawns the "Typst Preview" task defined in userTasks above (reveal: never /
            # hide: always, so no terminal panel appears). Unlike the extension's own task
            # this isn't filetype-scoped, so it resolves in any buffer — harmless, since
            # the URL is a no-op when nothing is being previewed.
            context = "VimControl && !menu";
            bindings = {
              "space t p" = [
                "task::Spawn"
                { task_name = "Typst Preview"; }
              ];
            };
          }
        ];
      };
    };
}
