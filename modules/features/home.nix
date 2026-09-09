{ self, inputs, ... }:
{
  # NixOS-side home-manager bootstrap: imports the HM module, wires every portable
  # homeManagerModule into peter, and consumes the wrapped shell as peter's login shell.
  flake.nixosModules.home =
    { pkgs, ... }:
    let
      shell = self.packages.${pkgs.stdenv.hostPlatform.system}.shell;
    in
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      # The wrapped `packages.shell` is the single source of truth for fish + starship.
      # Install it into the system profile so that `/run/current-system/sw/bin/fish` *is*
      # the wrapper, then set it as peter's shell. NixOS's `toShellPath` rewrites a shell
      # package to `/run/current-system/sw${shellPath}`, so the login shell only resolves
      # to the wrapper if the wrapper is what lives at that profile path. This mirrors the
      # nix-wrapper-modules zsh example (its `.install` module adds the wrapper to
      # `environment.systemPackages`; `asSystemDefault` sets it as the user shell).
      # We deliberately do NOT enable `programs.fish`: its plain fish package would collide
      # with the wrapper in `systemPackages`, and the wrapper is fully self-contained.
      environment.systemPackages = [ shell ];
      environment.shells = [ shell ];
      users.users.peter.shell = shell;

      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.users.peter = {
        imports = [
          # Everything portable; shared verbatim with the Mac via home-darwin.nix.
          self.homeManagerModules.common
          # Linux-only additions. nixvim is here rather than in `common` because
          # wl-clipboard's wayland dependency won't evaluate on darwin.
          self.homeManagerModules.nixvim
          self.homeManagerModules.packages-linux
          self.homeManagerModules.packages-gui
        ];
        home.stateVersion = "25.11";
      };
    };
}
