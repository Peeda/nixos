{ self, inputs, ... }:
{
  # darwin-side home-manager bootstrap: the mirror of features/home.nix. Imports the HM
  # darwin module, wires the shared `common` profile into peter, and consumes the wrapped
  # shell — the same store path `nix run .#shell` gives you.
  flake.darwinModules.home =
    { pkgs, ... }:
    let
      shell = self.packages.${pkgs.stdenv.hostPlatform.system}.shell;
    in
    {
      imports = [ inputs.home-manager.darwinModules.home-manager ];

      # Registers the wrapper in /etc/shells and puts it at /run/current-system/sw/bin/fish.
      #
      # Deliberately NO `users.users.peter.shell` here, unlike the NixOS side: that works on
      # NixOS because `toShellPath` rewrites a shell package to /run/current-system/sw/...,
      # but nix-darwin has no such rewrite, and `users.users.<n>` only takes effect for users
      # listed in `users.knownUsers` — which makes nix-darwin assume ownership of an account
      # it didn't create. For a pre-existing macOS account, set the login shell once by hand:
      #   chsh -s /run/current-system/sw/bin/fish
      # `programs.fish.enable` stays off for the same collision reason as on NixOS.
      environment.systemPackages = [ shell ];
      environment.shells = [ shell ];

      # home-manager's darwin module reads the home directory from here, so this much is
      # required. Declaring `users.users.<n>` does not by itself make nix-darwin manage the
      # account — only listing it in `users.knownUsers` would, which is what we're avoiding.
      users.users.peter = {
        name = "peter";
        home = "/Users/peter";
      };

      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.users.peter = {
        imports = [
          self.homeManagerModules.common
          # Darwin-only additions.
          self.homeManagerModules.darwin-keybindings
        ];
        home.stateVersion = "25.11";
      };
    };
}
