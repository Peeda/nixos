# Installing the minimal, ephemeral Framework 13

A full reinstall from scratch: back up, wipe the internal NVMe, install this flake, restore the
little state that's worth keeping. Root and `/home` are wiped on every boot afterwards; only
what's whitelisted in `modules/hosts/fw_13/persistence.nix` survives (under `/persist`).

**You need:**
- the backup drive: ext4, label `backup`, with the restic repo at `restic/` and its password
- a separate USB stick for the NixOS installer
- Wi-Fi credentials
- about 1 hour

---

## 1. Before wiping: verify the backup

Run these on the old system, with the backup drive mounted at `/run/media/peter/backup`
(`udisksctl mount -b /dev/disk/by-label/backup`).

```sh
export RESTIC_REPOSITORY=/run/media/peter/backup/restic
nix shell nixpkgs#restic

sudo -E restic snapshots                        # the "pre-minimal" snapshot is listed
sudo -E restic stats latest                     # size and file count look plausible
sudo -E restic check --read-data-subset=10%     # re-reads 10% of the data and verifies it
```

Check that each path you'll restore is in the snapshot. Every block should list files:

```sh
for p in /home/peter/.local/state/syncthing /home/peter/.ssh /home/peter/Sync /home/peter/nixos \
         /etc/ssh /etc/NetworkManager/system-connections \
         /var/lib/github-runner /var/lib/private/github-runner; do
  echo "== $p"; sudo -E restic ls latest "$p" | head -5
done
```

Do a test restore and compare. `diff` should print nothing:

```sh
sudo -E restic restore latest --target /tmp/rt --include /home/peter/Sync
sudo diff -r /home/peter/Sync /tmp/rt/home/peter/Sync && echo "Sync matches"
sudo rm -rf /tmp/rt
```

- [ ] Restic repo password saved somewhere other than this laptop. Without it the backup is unreadable.

## 2. Before wiping: prepare

- [ ] **Push the config.** The installer builds straight from GitHub:
  ```sh
  cd ~/nixos && git status && git push origin master
  ```
- [ ] **Make the installer USB.** Download the NixOS ISO (minimal or graphical) from
  <https://nixos.org/download>, then write it to the *installer stick*, not the backup drive:
  ```sh
  lsblk -o NAME,SIZE,MODEL,TRAN                    # identify the stick
  sudo dd if=nixos-*.iso of=/dev/disk/by-id/usb-<stick> bs=4M status=progress conv=fsync
  ```
- [ ] **Unplug the backup drive.** disko targets the NVMe by id, so it can't touch the backup
  drive anyway; unplugging it is just belt and braces.

## 3. Boot the installer

1. Plug in the installer stick, power on, and press **F12** at the Framework logo. Pick the
   stick.
2. Connect to Wi-Fi and enable flakes:
   ```sh
   sudo nmtui        # "Activate a connection" → your network
   ping -c1 github.com
   export NIX_CONFIG="experimental-features = nix-command flakes"
   ```

## 4. Partition, encrypt, format (wipes the internal NVMe)

```sh
sudo nix run github:nix-community/disko/latest -- \
  --mode destroy,format,mount --flake github:Peeda/nixos#myMachine
```

- It asks for a **new LUKS passphrase**, twice. You'll type it at every boot.
- The result: a GPT disk with a 1G ESP, then LUKS `cryptroot` holding btrfs subvolumes
  `@root`, `@nix`, `@persist` and `@swap`.

Check that everything is mounted:

```sh
findmnt -R /mnt          # /mnt, /mnt/nix, /mnt/persist, /mnt/boot, /mnt/.swapvol
```

## 5. Restore the whitelisted state

The restore pulls only these paths, about 19 GB, nearly all of it `~/Sync`. The rest of the
backup (conda, caches, …) stays in the backup.

Plug in the backup drive:

```sh
sudo mkdir -p /backup && sudo mount /dev/disk/by-label/backup /backup
export RESTIC_REPOSITORY=/backup/restic
S=/mnt/persist/.restore

sudo -E nix run nixpkgs#restic -- restore latest --tag pre-minimal --target $S \
  --include /home/peter/Sync \
  --include /home/peter/.local/state/syncthing \
  --include /home/peter/.ssh \
  --include /home/peter/nixos \
  --include /home/peter/.local/share/fish \
  --include /home/peter/.config/gh \
  --include /etc/ssh \
  --include /etc/NetworkManager/system-connections \
  --include /var/lib/github-runner \
  --include /var/lib/private/github-runner
```

If you didn't tag the snapshot, drop `--tag pre-minimal`. Then move everything into place:

```sh
sudo mv $S/home /mnt/persist/
sudo mkdir -p /mnt/persist/etc && sudo mv $S/etc/* /mnt/persist/etc/
sudo mv $S/var /mnt/persist/
sudo chmod 0700 /mnt/persist/var/lib/private
sudo rm -rf $S
sudo chown -R 1000:100 /mnt/persist/home/peter
```

> Keep `~/Sync` and `~/.local/state/syncthing` together: restore both or neither. Syncthing's
> database remembers what the folder contained, so restoring the database without the
> folder would look like a mass deletion.

## 6. Set the login password (required)

`/etc/shadow` is wiped every boot, so the password hash lives on `/persist`. **Without this
file you cannot log in.** Root is locked and there is no `passwd` fallback.

```sh
sudo mkdir -p /mnt/persist/secrets
nix shell nixpkgs#mkpasswd -c mkpasswd -m yescrypt \
  | sudo tee /mnt/persist/secrets/peter.hash >/dev/null      # type the password; it doesn't echo
sudo chmod 600 /mnt/persist/secrets/peter.hash
test -s /mnt/persist/secrets/peter.hash && echo "password file OK"
```

## 7. Install

```sh
sudo nixos-install --flake github:Peeda/nixos#myMachine --no-root-passwd
sudo umount /backup
reboot            # remove the installer stick
```

## 8. First boot

1. Enter the LUKS passphrase.
2. Log in as `peter` at tuigreet. niri and noctalia start.
3. Open a terminal with `Mod+Return` and check:

```sh
cat /etc/machine-id                                   # an id, not an error
git -C ~/nixos pull && git -C ~/nixos log -1 --oneline
syncthing cli show system | grep myID                # same device ID as before
systemctl status github-runner-cs1332-projects        # active
systemctl --failed                                    # ideally empty
swapon --show                                         # /.swapvol/swapfile, 8G
```

- **GitHub runner:** `peter-nixos2` should show **Idle** under the repo's
  Settings → Actions → Runners.
- **Persistence test:** run `touch ~/junk` and reboot. Afterwards, `~/junk` should be gone
  while `~/Sync` and Wi-Fi are still there.

---

## Everyday use

| Task | How |
|---|---|
| Apply config changes | edit `~/nixos`, `git add` any new files, run `rebuild` |
| Back up | plug in the drive, then run `backup` (restic of `/persist`) |
| Keybinds | `Mod+Shift+/` |
| Allow a website | add it to `allowlist` in `modules/features/browser.nix` |

### Keeping something new across reboots

1. Add its path to `modules/hosts/fw_13/persistence.nix`: system paths are absolute, and
   paths under `users.peter` are relative to `~`.
2. **Before rebooting**, copy its current contents to `/persist/<same path>`, e.g.
   ```sh
   sudo mkdir -p /persist/home/peter/.config
   sudo cp -a ~/.config/foo /persist/home/peter/.config/
   sudo chown -R peter:users /persist/home/peter/.config
   ```
3. Run `rebuild`.

### Recovering something you forgot to persist

Previous roots are kept for 14 days:

```sh
sudo mkdir -p /tmp/btrfs && sudo mount -o subvol=/ /dev/mapper/cryptroot /tmp/btrfs
ls /tmp/btrfs/old_roots/                          # one folder per boot, by timestamp
cp -a /tmp/btrfs/old_roots/<timestamp>/home/peter/<thing> ~/
sudo umount /tmp/btrfs
```

### Browsing or restoring the old backup later

```sh
export RESTIC_REPOSITORY=/run/media/peter/backup/restic
sudo -E restic mount /tmp/r                       # browse /tmp/r/snapshots/latest/...
sudo -E restic dump latest /home/peter/path/to/file > file
```

## Troubleshooting

- **Can't log in:** the password file is missing or empty. Boot the installer and unlock
  the disk with `sudo cryptsetup open /dev/disk/by-partlabel/disk-main-luks cryptroot`.
  Then mount the persist subvolume with
  `sudo mount -o subvol=@persist /dev/mapper/cryptroot /mnt`, and redo step 6 using
  `/mnt/secrets/peter.hash` as the path.
- **No Wi-Fi after a reboot:** check that `/persist/etc/NetworkManager/system-connections`
  has files. Otherwise reconnect with `nmtui`; the new connection is saved there.
- **The runner won't register:** the token in
  `/persist/var/lib/github-runner/newcs1332.token` may have expired. Put a new one there,
  delete the stale `peter-nixos2` runner on GitHub, then run
  `sudo systemctl restart github-runner-cs1332-projects`.
- **Syncthing shows a new device ID:** `~/.local/state/syncthing` wasn't restored. Accept the
  new device on your other machines and re-share the folder.
