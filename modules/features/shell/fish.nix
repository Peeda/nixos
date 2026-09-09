{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      # NixOS Nerd Font logo (U+F313) + trailing space. Built from a JSON \u escape so no
      # literal private-use-area glyph lives in the source (literals get stripped by some
      # editors/round-trips, which silently loses the icon).
      nixosLogo = "${builtins.fromJSON ''"\uf313"''} ";

      # Apple Nerd Font logo (U+F179) + trailing space, same escaping rationale.
      appleLogo = "${builtins.fromJSON ''"\uf179"''} ";

      isDarwin = pkgs.stdenv.hostPlatform.isDarwin;

      # fish's default theme colours. The wrapper bakes `--no-config`, which skips fish's
      # own interactive default-colour setup (so typed commands/errors/autosuggestions
      # would otherwise render plain white). Set them explicitly to restore the stock look
      # without relying on on-disk universal variables (keeps `nix run` portable).
      fishColors = ''
        set -g fish_color_normal --reset
        set -g fish_color_command --reset
        set -g fish_color_param cyan
        set -g fish_color_error brred
        set -g fish_color_comment red
        set -g fish_color_quote yellow
        set -g fish_color_operator brcyan
        set -g fish_color_escape brcyan
        set -g fish_color_end green
        set -g fish_color_redirection cyan --bold
        set -g fish_color_autosuggestion brblack
        set -g fish_color_cancel -r
        set -g fish_color_cwd green
        set -g fish_color_cwd_root red
        set -g fish_color_host --reset
        set -g fish_color_host_remote yellow
        set -g fish_color_user brgreen
        set -g fish_color_status red
        set -g fish_color_valid_path --underline
        set -g fish_color_history_current --bold
        set -g fish_color_search_match white --background=brblack --bold
        set -g fish_color_selection white --background=brblack --bold
        set -g fish_pager_color_description yellow --italics
        set -g fish_pager_color_prefix --bold --underline
        set -g fish_pager_color_progress brwhite --background=cyan --bold
        set -g fish_pager_color_selected_background -r
      '';

      # Starship is this shell's prompt, so it lives inline here rather than as its own
      # feature. We generate the config TOML ourselves and point STARSHIP_CONFIG at it:
      # the wrapper-modules starship wrapper injects settings via an env var on its own
      # bin/starship, but `starship init` emits calls to the *underlying* binary, which
      # bypasses that wrapper and loses the config. Generating the TOML avoids that.
      starshipConfig = (pkgs.formats.toml { }).generate "starship.toml" {
        format = "$os$username$hostname$directory$rust$fill$cmd_duration $time$line_break$character";

        os = {
          disabled = false;
          symbols.NixOS = nixosLogo;
          symbols.Macos = appleLogo;
        };

        fill.symbol = " ";

        username = {
          show_always = true;
          disabled = false;
          style_user = "#cba6f7 bold";
          format = ''[\[](red)[$user]($style)@'';
        };

        hostname = {
          ssh_only = false;
          style = "#f2cdcd bold";
          format = ''[computer]($style)[\]](red) [taking a gander at ](#eff1f5)'';
        };

        directory = {
          style = "#74c7ec bold underline";
          truncation_length = 2;
        };

        git_branch = {
          symbol = " ";
          format = ''\[[$symbol$branch]($style)\]'';
        };

        git_status.format = ''([\[$all_status$ahead_behind\]]($style))'';

        rust.format = ''\[[$symbol($version)]($style)\]'';
      };
    in
    {
      # A fully portable, runnable shell: `nix run <flake>#shell`.
      # Bundles its own CLI tools on PATH so it needs nothing from the host.
      packages.shell = inputs.wrapper-modules.wrappers.fish.wrap {
        inherit pkgs;

        shellAliases = {
          ls = "eza --icons";
          gsw = "cd ~/Programming/gsw/";
          reu = "cd ~/Programming/reu-caar/plaidlaylib/";
          unlink = "trash-put --trash-dir ~/.local/share/clitrash";
          # Same repo, different host attribute and rebuild command per platform.
          rebuild =
            if isDarwin then
              "sudo darwin-rebuild switch --flake ~/nixos/#myMac"
            else
              "sudo nixos-rebuild switch --flake ~/nixos/#myMachine";
        };

        configFile.content = ''
          set fish_greeting
          bind \cH 'backward-kill-word'

          # The wrapper bakes `--no-config`, which also puts fish into private mode: history
          # is neither read nor written, and with an empty history there are no
          # autosuggestions. Both lines are needed — erasing fish_private_mode is what lets
          # new commands be *saved*, while re-setting fish_history rebinds the session so the
          # existing ~/.local/share/fish/fish_history is *loaded*. Either alone leaves history
          # half-broken.
          set -e fish_private_mode
          set -g fish_history fish
          ${fishColors}
          set -gx STARSHIP_CONFIG ${starshipConfig}
          ${pkgs.starship}/bin/starship init fish | source
          krabby random 1-5 --no-gmax --no-regional
        '';

        # Tools referenced by the aliases / interactive init, made available on the
        # wrapper's own PATH so `nix run #shell` is self-contained on any machine.
        runtimePkgs = with pkgs; [
          eza
          krabby
          lazygit
          trash-cli
          starship
        ];
      };
    };
}
