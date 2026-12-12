{ ... }:
{
  # Ephemeral root: every boot, before / is mounted, the initrd swaps @root (which also holds
  # /home) for a fresh empty subvolume. Only /nix and /persist survive; persistence.nix
  # decides which paths are bind-mounted/symlinked back from /persist.
  #
  # The previous root is not deleted straight away: it is parked in old_roots/<timestamp> and
  # kept for 14 days. If you forgot to whitelist something, it is still recoverable:
  #   sudo mkdir -p /tmp/btrfs && sudo mount -o subvol=/ /dev/mapper/cryptroot /tmp/btrfs
  #   ls /tmp/btrfs/old_roots    # (/mnt does not exist on a fresh root)
  flake.nixosModules.myMachineRollback =
    { pkgs, ... }:
    {
      # Needed by both this service and preservation's inInitrd entries.
      boot.initrd.systemd.enable = true;
      boot.initrd.systemd.initrdBin = [
        pkgs.btrfs-progs
        pkgs.findutils
      ];

      boot.initrd.systemd.services.rollback-root = {
        description = "Replace btrfs @root with a fresh subvolume";
        wantedBy = [ "initrd.target" ];
        requires = [ "dev-mapper-cryptroot.device" ];
        after = [ "dev-mapper-cryptroot.device" ];
        before = [ "sysroot.mount" ];
        unitConfig.DefaultDependencies = "no";
        serviceConfig.Type = "oneshot";
        script = ''
          mkdir -p /btrfs_tmp
          mount -t btrfs -o subvol=/ /dev/mapper/cryptroot /btrfs_tmp

          if [[ -e /btrfs_tmp/@root ]]; then
            mkdir -p /btrfs_tmp/old_roots
            timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/@root)" "+%Y-%m-%d_%H-%M-%S")
            mv /btrfs_tmp/@root "/btrfs_tmp/old_roots/$timestamp"
          fi

          # systemd creates nested subvolumes (/var/lib/machines, /var/lib/portables), and a
          # subvolume can't be deleted while it still contains others.
          delete_subvolume_recursively() {
            IFS=$'\n'
            for i in $(btrfs subvolume list -o "$1" | cut -f 9- -d ' '); do
              delete_subvolume_recursively "/btrfs_tmp/$i"
            done
            btrfs subvolume delete "$1"
          }

          for i in $(find /btrfs_tmp/old_roots/ -mindepth 1 -maxdepth 1 -mtime +14); do
            delete_subvolume_recursively "$i"
          done

          btrfs subvolume create /btrfs_tmp/@root
          umount /btrfs_tmp
        '';
      };
    };
}
