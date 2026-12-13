{ ... }:
{
  # Key-only SSH, mainly so the Mac can drive the Framework (build, screenshot the rice).
  # The ed25519 host key is persisted in persistence.nix, so the fingerprint survives the
  # root wipe.
  flake.nixosModules.myMachineSsh = {
    services.openssh = {
      enable = true;
      # Only the persisted key. The default list also has RSA, which isn't persisted and
      # would be regenerated (with a new fingerprint) every boot.
      hostKeys = [
        {
          path = "/etc/ssh/ssh_host_ed25519_key";
          type = "ed25519";
        }
      ];
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
        AllowUsers = [ "peter" ];
      };
    };

    users.users.peter.openssh.authorizedKeys.keys = [
      # MacBook
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOq6ogPspBl/V0c5QQrlOcwO7+XvCVU+jC7PVGxAa6/F peter@Peters-MacBook-Neo.local"
    ];
  };
}
