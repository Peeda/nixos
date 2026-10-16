{ self, inputs, ... }:
{
  flake.nixosModules.myMachineConfiguration =
    { pkgs, lib, ... }:
    {
      # Edit this configuration file to define what should be installed on
      # your system.  Help is available in the configuration.nix(5) man page
      # and in the NixOS manual (accessible by running ‘nixos-help’).
      imports = [
        self.nixosModules.myMachineHardware
        self.nixosModules.home
        self.nixosModules.plasma
      ];

      xdg.portal = {
        enable = true;
        xdgOpenUsePortal = true;
      };

      services.github-runners.cs1332-projects = {
        enable = true;
        name = "peter-nixos2";
        url = "https://github.gatech.edu/cs-1332-fall-2026/projects";
        tokenFile = "/var/lib/github-runner/newcs1332.token";
        extraLabels = [ "nixos" ];

        extraPackages = with pkgs; [
          jdk25 # base.jar needs class file v69
          (python3.withPackages (ps: [ ps.pytz ])) # run_autograder imports pytz
          gawk # run_all.sh preflight parses javac -version
          gnugrep
          gnused
          findutils
        ];
      };

      services.xserver.videoDrivers = [
        "displaylink"
        "modesetting"
      ];

      boot.extraModprobeConfig = ''
        options usb-storage quirks=13fe:6500:u
        options evdi initial_device_count=4
      '';
      # Bootloader.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      powerManagement.powertop.enable = true;

      boot.kernelParams = [
        "i2c_designware.polling_mode=Y"
        "amdgpu.dcdebugmask=0x10"
      ];

      networking.firewall.enable = false;

      time.hardwareClockInLocalTime = true;
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = false;
      };

      fileSystems."/mnt" = {
        device = "tmpfs";
        fsType = "tmpfs";
        options = [
          "size=5G"
          "mode=0755"
        ];
      };

      systemd.tmpfiles.rules = [
        "d /mnt/ssd0 0777 root root -"
        "d /mnt/ssd1 0777 root root -"
        "d /mnt/ssd2 0777 root root -"
        "d /mnt/ssd3 0777 root root -"
        "d /mnt/ssd4 0777 root root -"
        "d /mnt/ssd5 0777 root root -"
        "d /mnt/ssd6 0777 root root -"
        "d /mnt/ssd7 0777 root root -"
        "d /mnt/ssd8 0777 root root -"
        "d /mnt/ssd9 0777 root root -"
        "d /mnt/ssd10 0777 root root -"
        "d /mnt/ssd11 0777 root root -"
        "d /mnt/ssd12 0777 root root -"
        "d /mnt/ssd13 0777 root root -"
        "d /mnt/ssd14 0777 root root -"
        "d /mnt/ssd15 0777 root root -"
        "d /mnt/ssd16 0777 root root -"
        "d /mnt/ssd17 0777 root root -"
        "d /mnt/ssd18 0777 root root -"
        "d /mnt/ssd19 0777 root root -"
        "d /mnt/ssd20 0777 root root -"
        "d /mnt/ssd21 0777 root root -"
        "d /mnt/ssd22 0777 root root -"
        "d /mnt/ssd23 0777 root root -"
        "d /mnt/ssd24 0777 root root -"
        "d /mnt/ssd25 0777 root root -"
        "d /mnt/ssd26 0777 root root -"
        "d /mnt/ssd27 0777 root root -"
        "d /mnt/ssd28 0777 root root -"
        "d /mnt/ssd29 0777 root root -"
        "d /mnt/ssd30 0777 root root -"
      ];

      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];

      networking.hostName = "nixos"; # Define your hostname.
      # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

      # Configure network proxy if necessary
      # networking.proxy.default = "http://user:password@proxy:port/";
      # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

      # Enable networking
      networking.networkmanager.enable = true;

      # Set your time zone.
      time.timeZone = "America/New_York";

      # Select internationalisation properties.
      i18n.defaultLocale = "en_US.UTF-8";

      i18n.extraLocaleSettings = {
        LC_ADDRESS = "en_US.UTF-8";
        LC_IDENTIFICATION = "en_US.UTF-8";
        LC_MEASUREMENT = "en_US.UTF-8";
        LC_MONETARY = "en_US.UTF-8";
        LC_NAME = "en_US.UTF-8";
        LC_NUMERIC = "en_US.UTF-8";
        LC_PAPER = "en_US.UTF-8";
        LC_TELEPHONE = "en_US.UTF-8";
        LC_TIME = "en_US.UTF-8";
      };

      # X11/Plasma/SDDM live in self.nixosModules.plasma (modules/features/desktop/plasma.nix).

      # Configure keymap in X11
      services.xserver.xkb = {
        layout = "us";
        variant = "";
      };

      # Enable CUPS to print documents.
      services.printing.enable = true;

      # Enable sound with pipewire.
      services.pulseaudio.enable = false;
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };

      users.users.peter = {
        isNormalUser = true;
        description = "peter";
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
        packages = with pkgs; [
          kdePackages.kate
        ];
      };

      # firefox + user GUI apps live in self.homeManagerModules.packages (modules/features/packages.nix).
      nixpkgs.config.allowUnfree = true;

      environment.systemPackages = [
        (pkgs.writeShellScriptBin "clear-ssds" ''
          for dir in /mnt/ssd*/; do
            echo "Clearing $dir"
            rm -rf "$dir"/*
          done
          echo "Done"
        '')
      ];
      fonts.packages = with pkgs; [
        corefonts
        nerd-fonts.jetbrains-mono
        noto-fonts-cjk-sans
      ];
      # `rebuild` and the rest of peter's interactive aliases live in the wrapped shell
      # (modules/features/shell/fish.nix) — the login shell runs with --no-config, so
      # environment.shellAliases would not reach it anyway.

      services.openssh.enable = true;
      system.stateVersion = "25.11"; # Did you read the comment?

    };
}
