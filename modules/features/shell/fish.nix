{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      # Starship is this shell's prompt, so it lives inline here rather than as its
      # own feature. The settings are baked into the wrapped `bin/starship`.
      starship = inputs.wrapper-modules.wrappers.starship.wrap {
        inherit pkgs;
        settings = {
          format = "$os$username$hostname$directory$rust$fill$cmd_duration $time$line_break$character";

          os = {
            disabled = false;
            symbols.NixOS = " ";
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
        };

        configFile.content = ''
          set fish_greeting
          bind \cH 'backward-kill-word'
          ${starship}/bin/starship init fish | source
          krabby random 1-5 --no-gmax --no-regional
        '';

        # Tools referenced by the aliases / interactive init, made available on the
        # wrapper's own PATH so `nix run #shell` is self-contained on any machine.
        runtimePkgs = with pkgs; [
          eza
          krabby
          lazygit
          trash-cli
        ];
      };
    };
}
