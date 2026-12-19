{ self, ... }:
{
  # Minimal, ephemeral Framework 13. / and /home are wiped every boot (rollback.nix); what
  # survives is decided by the whitelist in persistence.nix.
  flake.nixosModules.myMachineConfiguration =
    { pkgs, lib, ... }:
    {
      imports = [
        self.nixosModules.myMachineHardware
        self.nixosModules.myMachineDisko
        self.nixosModules.myMachineRollback
        self.nixosModules.myMachinePersistence
        self.nixosModules.myMachineSsh
        self.nixosModules.home
        self.nixosModules.niriSession
      ];

      networking.hostName = "fw-minimal";

      # /etc/shadow is wiped with the rest of /, so passwords can't be set imperatively
      # (`passwd` changes would vanish at reboot). The hash lives on /persist instead:
      #   mkpasswd -m yescrypt | sudo tee /persist/secrets/peter.hash
      users.mutableUsers = false;
      users.users.peter = {
        isNormalUser = true;
        description = "peter";
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
        hashedPasswordFile = "/persist/secrets/peter.hash";
      };
      # No root password: use sudo from peter.
      users.users.root.hashedPassword = "!";
      # sudo records "lecture shown" under /var/db/sudo, which is wiped each boot; skip it.
      security.sudo.extraConfig = "Defaults lecture = never";

      services.github-runners.cs1332-projects = {
        enable = true;
        name = "peter-nixos2";
        url = "https://github.gatech.edu/cs-1332-fall-2026/projects";
        # Persisted via /var/lib/github-runner in persistence.nix.
        tokenFile = "/var/lib/github-runner/newcs1332.token";
        extraLabels = [ "nixos" ];

        extraPackages = with pkgs; [
          jdk25 # base.jar needs class file v69
          (python3.withPackages (ps: [ ps.pytz ])) # run_autograder imports pytz
          ast-grep # run_autograder's hidden "Code review:" flags
          zip # ci/preflight.sh: homework zip_autograder.py and the handouts shell out to it
          gawk # run_all.sh preflight parses javac -version
          gnugrep
          gnused
          findutils
        ];
      };

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      boot.kernelParams = [
        # DC_DISABLE_PSR: Panel Self Refresh causes stutter/lag on the Framework 13 AMD panel.
        "amdgpu.dcdebugmask=0x10"
      ];

      powerManagement.powertop.enable = true;

      networking.networkmanager.enable = true;
      networking.networkmanager.plugins = [ pkgs.networkmanager-openconnect ];
      networking.firewall.enable = false;

      hardware.bluetooth = {
        enable = true;
        powerOnBoot = false;
      };

      time.timeZone = "America/New_York";
      time.hardwareClockInLocalTime = true;
      i18n.defaultLocale = "en_US.UTF-8";

      services.pulseaudio.enable = false;
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
      };

      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
      nixpkgs.config.allowUnfree = true;

      # System-wide (not HM) so `sudo restic` finds it — see the `backup` alias in
      # shell/fish.nix.
      environment.systemPackages = [ pkgs.restic ];

      fonts.packages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.ioskeleyMono # the rice's font (features/theme.nix)
        pkgs.nerd-fonts.gohufont # previous rice font; rice-preview.nix still uses it
        pkgs.nerd-fonts.jetbrains-mono
      ];

      # Only for `nix run .#nixosConfigurations.myMachine.config.system.build.vmWithDisko`
      # (boots this exact disk layout in QEMU; the LUKS passphrase there is "disko").
      # Serial console + a throwaway password, since /persist/secrets doesn't exist in the VM.
      virtualisation.vmVariantWithDisko = {
        boot.kernelParams = [ "console=ttyS0,115200" ];
        users.users.peter.hashedPasswordFile = lib.mkForce null;
        users.users.peter.password = "test";
        users.users.root.hashedPassword = lib.mkForce null;
        users.users.root.password = "test";
        virtualisation.memorySize = 4096;
        virtualisation.cores = 4;
        # niri needs a GPU it can render on; QEMU's default VGA has none. virtio-vga-gl +
        # virgl passes rendering through to the host's GPU.
        virtualisation.qemu.options = [
          "-vga none"
          "-device virtio-vga-gl"
          "-display gtk,gl=on,grab-on-hover=on"
        ];
        services.github-runners.cs1332-projects.enable = lib.mkForce false;
      };

      # Fresh install on this branch, so the release it was installed with.
      system.stateVersion = "26.11";
    };
}
