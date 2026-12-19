{ inputs, ... }:
{
  # THE WHITELIST. / and /home are wiped every boot (rollback.nix); anything listed here is
  # stored under /persist and mounted (or symlinked) back into place. To keep something new:
  #   1. add its path below (system paths absolute, peter's paths relative to ~),
  #   2. copy the current contents to /persist/<same path> BEFORE rebooting, e.g.
  #        sudo mkdir -p /persist/home/peter/.config && sudo cp -a ~/.config/foo /persist/home/peter/.config/
  #   3. rebuild.
  # To see what would be lost on reboot:
  #   sudo fd --one-file-system --base-directory / --type f --hidden --exclude '{tmp,proc,sys,dev,run,nix,persist,boot}'
  flake.nixosModules.myMachinePersistence = {
    imports = [ inputs.preservation.nixosModules.default ];

    preservation.enable = true;
    preservation.preserveAt."/persist" = {
      directories = [
        # NixOS's uid/gid allocation map; must exist before users are created.
        {
          directory = "/var/lib/nixos";
          inInitrd = true;
        }
        "/var/log"
        "/var/lib/systemd/timers"
        "/var/lib/systemd/rfkill"
        "/var/lib/systemd/coredump"
        "/var/lib/bluetooth"
        "/etc/NetworkManager/system-connections" # saved Wi-Fi / VPN
        {
          directory = "/etc/eduroam";
          group = "wpa_supplicant";
          mode = "0750";
        }
        # GitHub runner (DynamicUser): the token files live in /var/lib/github-runner and the
        # registration (.runner/.credentials) under /var/lib/private/github-runner. Without
        # these it would try to re-register on every boot.
        "/var/lib/github-runner"
        {
          directory = "/var/lib/private";
          mode = "0700";
        }
      ];

      files = [
        # Symlinked rather than bind-mounted so systemd's first-boot logic still works; see
        # the machine-id commit wiring at the bottom of this file.
        {
          file = "/etc/machine-id";
          inInitrd = true;
          how = "symlink";
          configureParent = true;
        }
        {
          file = "/etc/ssh/ssh_host_ed25519_key";
          how = "symlink";
          configureParent = true;
        }
        {
          file = "/etc/ssh/ssh_host_ed25519_key.pub";
          how = "symlink";
          configureParent = true;
        }
        {
          file = "/var/lib/systemd/random-seed";
          how = "symlink";
          inInitrd = true;
          configureParent = true;
        }
      ];

      users.peter = {
        directories = [
          "Sync" # Syncthing folder
          "Programming" # code checkouts
          ".local/state/syncthing" # Syncthing identity (cert/key) + config.xml: keeps the device ID
          {
            directory = ".ssh";
            mode = "0700";
          }
          ".local/share/fish" # shell history
          ".config/gh" # gh auth token
          ".local/share/direnv" # `direnv allow` decisions
          ".local/share/nvim" # project.nvim's recent projects, plus shada (marks, : history)
          ".local/state/wireplumber" # volume / default sink
          "Zotero" # library database + attachments
          ".zotero" # profile: prefs, sync login
          # shell-state.json records the last-seen version; without it noctalia re-asks the
          # telemetry question on every boot. Whole dir: it rewrites the file, which can break
          # a single-file bind mount.
          ".cache/noctalia"
          # add more here
        ];
        files = [ ];
      };
    };

    # Parents of persisted paths that aren't themselves persisted would be created root:root,
    # locking peter out of e.g. ~/.config.
    systemd.tmpfiles.settings.preservation =
      let
        mine = {
          user = "peter";
          group = "users";
          mode = "0755";
        };
      in
      {
        "/home/peter/.cache".d = mine;
        "/home/peter/.config".d = mine;
        "/home/peter/.local".d = mine;
        "/home/peter/.local/share".d = mine;
        "/home/peter/.local/state".d = mine;
      };

    # machine-id: on the very first boot /persist/etc/machine-id doesn't exist yet. Seed it with
    # "uninitialized" so systemd treats the boot as a first boot and generates an id, then let
    # systemd-machine-id-commit write that id through to /persist.
    boot.initrd.systemd.tmpfiles.settings.preservation."/sysroot/persist/etc/machine-id".f = {
      argument = "uninitialized";
    };
    systemd.services.systemd-machine-id-commit = {
      unitConfig.ConditionPathIsMountPoint = [
        ""
        "/persist/etc/machine-id"
      ];
      serviceConfig.ExecStart = [
        ""
        "systemd-machine-id-setup --commit --root /persist"
      ];
    };
  };
}
