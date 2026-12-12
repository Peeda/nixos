{ inputs, ... }:
{
  # Declarative disk layout for the Framework's internal NVMe. disko turns this one file into
  # both the partition/format script (used once, from the installer) and the fileSystems.* /
  # swapDevices entries the running system mounts — so hardware.nix carries no UUIDs.
  #
  #   ESP (1G, /boot)  +  LUKS "cryptroot" -> btrfs
  #     @root     /          wiped on every boot by rollback.nix (also holds /home)
  #     @nix      /nix       the store; survives
  #     @persist  /persist   the whitelist target of persistence.nix; survives
  #     @swap     /.swapvol  8G swapfile
  #     old_roots/           not a mountpoint; rollback.nix parks previous roots here
  flake.nixosModules.myMachineDisko = {
    imports = [ inputs.disko.nixosModules.disko ];

    disko.devices.disk.main = {
      type = "disk";
      # by-id, never /dev/nvme0n1 or /dev/sdX: the format step must not be able to hit the
      # external backup SSD, whatever order the kernel enumerates disks in.
      device = "/dev/disk/by-id/nvme-WD_BLACK_SN770_250GB_23013S802343";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          luks = {
            size = "100%";
            content = {
              type = "luks";
              # rollback.nix keys on this name (/dev/mapper/cryptroot).
              name = "cryptroot";
              # No keyFile: disko prompts for the passphrase while formatting, and the
              # initrd prompts for it at boot.
              settings.allowDiscards = true;
              content = {
                type = "btrfs";
                extraArgs = [ "-f" ];
                subvolumes =
                  let
                    opts = [
                      "compress=zstd"
                      "noatime"
                    ];
                  in
                  {
                    "@root" = {
                      mountpoint = "/";
                      mountOptions = opts;
                    };
                    "@nix" = {
                      mountpoint = "/nix";
                      mountOptions = opts;
                    };
                    "@persist" = {
                      mountpoint = "/persist";
                      mountOptions = opts;
                    };
                    "@swap" = {
                      mountpoint = "/.swapvol";
                      swap.swapfile.size = "8G";
                    };
                  };
              };
            };
          };
        };
      };
    };

    # preservation seeds /persist/etc/machine-id and bind-mounts /var/lib/nixos from /persist
    # in the initrd, so it must be mounted there, not later in stage 2.
    fileSystems."/persist".neededForBoot = true;
    # vmWithDisko rebuilds the VM's fileSystems from the disko layout via
    # virtualisation.fileSystems and would drop the line above, so repeat it there; without
    # it the VM mounts /persist over the machine-id seed and no longer matches the laptop.
    virtualisation.vmVariantWithDisko.virtualisation.fileSystems."/persist".neededForBoot = true;
  };
}
