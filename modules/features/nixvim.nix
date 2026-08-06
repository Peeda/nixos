{ inputs, ... }:
{
  flake.homeManagerModules.nixvim =
    { ... }:
    {
      imports = [ inputs.nixvim.homeManagerModules.default ];
      programs.nixvim.enable = true;
    };
}
