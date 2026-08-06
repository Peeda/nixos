{ self, inputs, ... }:
{
  # NixOS-side home-manager bootstrap: imports the HM module, wires every portable
  # homeManagerModule into peter, and consumes the wrapped shell as peter's login shell.
  flake.nixosModules.home =
    { pkgs, ... }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      # The wrapped `packages.shell` is the single source of truth for fish + starship.
      programs.fish.enable = true;
      users.users.peter.shell = self.packages.${pkgs.system}.shell;
      environment.shells = [ self.packages.${pkgs.system}.shell ];

      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.users.peter = {
        imports = [
          self.homeManagerModules.ghostty
          self.homeManagerModules.git
          self.homeManagerModules.direnv
          self.homeManagerModules.zed
          self.homeManagerModules.nixvim
          self.homeManagerModules.packages
        ];
        home.stateVersion = "25.11";
      };
    };
}
