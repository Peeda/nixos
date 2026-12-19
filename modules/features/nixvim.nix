{ inputs, ... }:
{
  flake.homeManagerModules.nixvim =
    { lib, ... }:
    {
      imports = [ inputs.nixvim.homeManagerModules.default ];
      programs.nixvim = {
        enable = true;
        # Pin the nixpkgs nixvim builds from, rather than leaving it at its default.
        # Peeda/Nixvim makes upstream nixvim's nixpkgs follow its own, which nixvim
        # detects as an unintended `follows` and warns about. Defining `source`
        # explicitly suppresses that warning; this value is exactly what the default
        # already resolved to, so nothing about the build changes.
        #
        # Note this is deliberately NOT `nixpkgs.pkgs = pkgs` (i.e. reusing the host's
        # nixpkgs). That would drop the second nixpkgs evaluation, but Peeda/Nixvim's
        # config is written against its own rev — e.g. treesitter.nix references the
        # `tmux` grammar in `vimPlugins.nvim-treesitter.builtGrammars`, which no longer
        # exists in this flake's nixpkgs. Unifying the two means fixing that upstream
        # in the Peeda/Nixvim repo first.
        nixpkgs.source = inputs.nixvim.inputs.nixpkgs;

        # Match the desktop's Rosé Pine Moon (features/theme.nix). Peeda/Nixvim enables
        # catppuccin, so switch that off here and use rose-pine instead. No italics, as
        # Peeda/Nixvim's catppuccin had (no_italic).
        colorschemes.catppuccin.enable = lib.mkForce false;
        colorschemes.rose-pine = {
          enable = true;
          settings = {
            variant = "moon";
            styles.italic = false;
          };
        };

        # Focus mode: zen-mode centres the buffer and hides UI; twilight dims
        # everything outside the current block of code while it's on.
        plugins.zen-mode = {
          enable = true;
          settings.plugins.twilight.enabled = true;
        };
        plugins.twilight.enable = true;

        # Projects: project.nvim records each project root you open (detected by .git,
        # Makefile, package.json and similar markers) and cds into it; `<leader>sp`
        # lists them in Telescope. Its history lives in ~/.local/share/nvim, which
        # persistence.nix keeps.
        plugins.project-nvim = {
          enable = true;
          enableTelescope = true;
        };
        keymaps = [
          {
            mode = "n";
            key = "<leader>z";
            action = "<cmd>ZenMode<CR>";
            options.desc = "Toggle [Z]en (focus) mode";
          }
          {
            mode = "n";
            key = "<leader>sp";
            action = "<cmd>Telescope projects<CR>";
            options.desc = "[S]earch recent [P]rojects";
          }
        ];
      };
    };
}
