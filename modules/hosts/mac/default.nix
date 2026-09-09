{ self, inputs, ... }:
{
  flake.darwinConfigurations.myMac = inputs.nix-darwin.lib.darwinSystem {
    modules = [ self.darwinModules.myMacConfiguration ];
  };
}
