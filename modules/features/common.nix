{ self, ... }:
{
  # The portable HM slices every peter gets, on any platform. Both the NixOS bridge
  # (home.nix) and the darwin bridge (home-darwin.nix) import this, so the two hosts
  # can't drift apart in what they configure.
  #
  # Note `nixvim` is deliberately NOT here: its clipboard providers pull wl-clipboard,
  # whose wayland dependency refuses to evaluate on darwin. It stays a Linux-only
  # import in home.nix. See CLAUDE.md's macOS section.
  flake.homeManagerModules.common = {
    imports = [
      self.homeManagerModules.git
      self.homeManagerModules.direnv
      self.homeManagerModules.zed
      self.homeManagerModules.ghostty
      self.homeManagerModules.packages
    ];
  };
}
