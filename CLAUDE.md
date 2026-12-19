# CLAUDE.md

Guidance for working in this repository. This is a personal NixOS configuration for a
Framework 13 (AMD) laptop, organized with the **dendritic pattern**.

The machine is **minimal and ephemeral**. Root and `/home` are wiped on every boot (btrfs
rollback), and only a whitelist under `/persist` survives (nix-community/preservation). The
desktop is niri + noctalia, with a greetd TTY login. The only browser is a policy-locked
Firefox. Files arrive via Syncthing. The old Plasma + macOS setup was removed; it's in git
history before the commit that introduced this layout.

The dendritic pattern is the most
important thing to understand here and is poorly documented elsewhere, so most of this file
explains it, grounded in the real examples in `modules/`.

## TL;DR mental model

- Every `.nix` file under `modules/` is a **flake-parts module**, auto-discovered and merged.
  There is no central list of imports — you add a feature by adding a file.
- A file contributes to the flake by setting one of a few well-known outputs:
  - `flake.nixosModules.<name>` — a NixOS module (system-level config).
  - `flake.homeManagerModules.<name>` — a portable, user-agnostic Home Manager module.
  - `perSystem.packages.<name>` — a standalone, runnable package (often a *wrapped* program).
- Files reference each other by name through `self`: `self.nixosModules.<name>`,
  `self.homeManagerModules.<name>`, `self.packages.${system}.<name>`.
- Composition happens by **merging**, not by a build script. Many files can each add a slice of
  `home-manager.users.peter`, and the module system merges them.

Reference for the philosophy: the "parts wrapped" approach from
<https://www.vimjoyer.com/vid79-parts-wrapped> and BirdeeHub's
[`nix-wrapper-modules`](https://github.com/BirdeeHub/nix-wrapper-modules).

## How the wiring actually works

### The entrypoint
[`flake.nix`](flake.nix) is deliberately tiny:

```nix
outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
```

`import-tree` walks `./modules` recursively and hands **every** `.nix` file to flake-parts as a
module. So the directory layout is organizational only — nesting a file deeper does not change
what it can do.

### The two "layers" a file can write to
Each file is a function `{ self, inputs, lib, ... }: { ... }` returning a flake-parts module.
Inside it you may set:

- **Flake-level outputs** — `flake.nixosModules.*`, `flake.homeManagerModules.*`,
  `flake.nixosConfigurations.*`. These are evaluated once, system-independent.
- **`perSystem`** — `perSystem = { pkgs, ... }: { packages.foo = ...; }`. Evaluated once per
  system in [`modules/parts.nix`](modules/parts.nix)'s `systems` list. This is where runnable
  packages live.

Note the two different `pkgs`:
- In a `flake.nixosModules.<name>` value, `pkgs`/`lib`/`config` are the **NixOS module**
  arguments (the running system's pkgs).
- In `perSystem = { pkgs, ... }`, `pkgs` is flake-parts' per-system pkgs.
- The outer `self` and `inputs` are always the flake's, captured lexically from the file's
  top-level function — that's how a NixOS module can reference `self.packages.${pkgs.system}.shell`.

### `parts.nix` — the one bit of required plumbing
[`modules/parts.nix`](modules/parts.nix) does two things:
1. Declares the `systems` list for `perSystem`.
2. **Declares the `flake.homeManagerModules` option.** flake-parts declares `nixosModules` out
   of the box but *not* `homeManagerModules`, so without this declaration multiple files each
   setting `flake.homeManagerModules.<name>` fails to merge with
   "option ... is defined multiple times ... no option has been declared". If you introduce a
   new merged flake output (e.g. `darwinModules`), declare it here the same way.

## The three kinds of feature (with real examples)

### 1. Wrapped runnable packages — `perSystem.packages.<name>`
The dendritic-with-wrappers idea: a program + its config compiled into a **self-contained,
portable derivation** you can `nix run` on any machine — no NixOS, no Home Manager, no specific
user required.

- [`modules/features/shell/fish.nix`](modules/features/shell/fish.nix) → `packages.shell`:
  wraps fish (with starship inlined and CLI tools bundled onto its own PATH via `runtimePkgs`).
  Runnable with `nix run .#shell` / `nix run github:Peeda/nixos#shell`.
- [`modules/features/niri.nix`](modules/features/niri.nix) → `packages.myNiri`: the
  compositor with its whole config. The wrapper *replaces* niri's default config, so every
  keybind must be listed there. It spawns programs by absolute store path.
- [`modules/features/noctalia.nix`](modules/features/noctalia.nix) → `packages.myNoctalia`:
  the whole desktop shell (bar, launcher, notifications, OSD, lock screen, idle). niri starts
  it and binds keys to its IPC (`noctalia-shell ipc call <target> <fn>`). Its settings are a
  read-only store file, so changes made in its settings GUI are not saved; mirror them here.
- [`modules/features/browser.nix`](modules/features/browser.nix) → `packages.lockedFirefox`:
  `pkgs.wrapFirefox … { extraPolicies }`. A URL allowlist (`WebsiteFilter`) and blocked
  devtools/about:config/extensions are baked into the package. Edit the `allowlist` at the
  top.

The fish and niri packages use `inputs.wrapper-modules.wrappers.<program>.wrap { inherit pkgs; ... }`. Only some
programs have wrappers (fish, starship, niri, alacritty, kitty, … — but **not** ghostty). To
find the exact options a wrapper accepts, read its `module.nix` in the `nix-wrapper-modules`
source (e.g. the fish wrapper exposes `configFile.content`, `shellAliases`, `abbreviations`,
`runtimePkgs`, `binName`, …).

### 2. Portable Home Manager modules — `flake.homeManagerModules.<name>`
User-agnostic slices of Home Manager config. They set `programs.*` / `home.*` **directly**, with
no `home-manager.users.<name>` wrapper and no reference to a specific user — that's what makes
them portable and reusable.

Examples: [`ghostty.nix`](modules/features/ghostty.nix),
[`git.nix`](modules/features/git.nix), [`direnv.nix`](modules/features/direnv.nix),
[`nixvim.nix`](modules/features/nixvim.nix), [`packages.nix`](modules/features/packages.nix),
[`packages-linux.nix`](modules/features/packages-linux.nix) (Syncthing),
[`desktop/desktop.nix`](modules/features/desktop/desktop.nix) (zathura, imv, cursor).

**The rice** lives in [`theme.nix`](modules/features/theme.nix) as `flake.lib.theme`: a
Rosé Pine Moon palette and the IoskeleyMono font (packaged in
[`fonts/ioskeley.nix`](modules/features/fonts/ioskeley.nix)). niri, noctalia, ghostty, zathura
and the fish prompt all read it through `self.lib.theme`, so a retheme means editing that one
file, plus the matching colorscheme in [`nixvim.nix`](modules/features/nixvim.nix).
`flake.lib` needs no declaration in `parts.nix` because it isn't merged from several files.

**Previewing theme changes:** show colour schemes, fonts and other look changes as previews
in the conversation (rendered mock-ups of the bar, terminal and editor) for the user to pick
from before editing the config. Don't use the old workflow of SSHing into the Framework to
rebuild and screenshot it.

They do nothing on their own — they must be imported into a real HM user (see `home.nix` below).

### 3. NixOS modules — `flake.nixosModules.<name>`
System-level configuration.
[`modules/features/desktop/niri-session.nix`](modules/features/desktop/niri-session.nix)
enables `programs.niri` with the wrapped package (session, portals, polkit), greetd+tuigreet,
and upower (noctalia's battery widget). Host hardware, disk layout, rollback, persistence and the host aggregate
live under [`modules/hosts/fw_13/`](modules/hosts/fw_13/).

## How a host is assembled

```
flake.nixosConfigurations.myMachine              # hosts/fw_13/default.nix
  └── self.nixosModules.myMachineConfiguration   # hosts/fw_13/configuration.nix
        imports = [
          self.nixosModules.myMachineHardware    # hosts/fw_13/hardware.nix
          self.nixosModules.myMachineDisko       # hosts/fw_13/disko.nix    (partitions + fileSystems)
          self.nixosModules.myMachineRollback    # hosts/fw_13/rollback.nix (wipe / each boot)
          self.nixosModules.myMachinePersistence # hosts/fw_13/persistence.nix (THE WHITELIST)
          self.nixosModules.home                 # features/home.nix
          self.nixosModules.niriSession          # features/desktop/niri-session.nix
        ];
```

- [`hosts/fw_13/configuration.nix`](modules/hosts/fw_13/configuration.nix) holds **only
  host/system config**: bootloader, networking, users, the GitHub runner, and so on, plus
  those imports.
- [`features/home.nix`](modules/features/home.nix) is the **bridge** between the portable HM
  modules and the actual user. It imports the Home Manager NixOS module, sets `useGlobalPkgs` /
  `useUserPackages`, and lists the portable modules in `home-manager.users.peter.imports`
  (git, direnv, ghostty, nixvim, packages, packages-linux, desktop).

### The shell is the "single source of truth" pattern
peter's **login shell is the wrapped package**, not a separate Home Manager `programs.fish`.
`features/home.nix` wires it in three coordinated lines:

```nix
let shell = self.packages.${pkgs.system}.shell; in {
  environment.systemPackages = [ shell ];   # makes /run/current-system/sw/bin/fish BE the wrapper
  environment.shells         = [ shell ];
  users.users.peter.shell    = shell;
}
```

So `nix run .#shell` and the daily login shell are literally the *same store path*. There is
intentionally no `programs.fish`/`programs.starship` Home Manager config — edit the wrapper in
`shell/fish.nix` instead. (Ghostty is separate: it can't be wrapped by this lib, so it stays a
Home Manager program in `ghostty.nix`.)

**The work is split across two files** (definition vs. system wiring — the dendritic split):

- [`features/shell/fish.nix`](modules/features/shell/fish.nix) *defines and exports* the package
  (`perSystem.packages.shell = wrappers.fish.wrap { … }`). It touches nothing system-level — no
  `systemPackages`, no user. It's just a portable derivation. **All interactive shell config
  lives here**: `shellAliases` (including `rebuild`), `configFile.content`, the inlined starship
  config, the `fish_color_*` theme, and the bundled `runtimePkgs`. Because it runs `--no-config`,
  this file is the *only* place aliases/colours/prompt come from — `environment.shellAliases`,
  `programs.fish`, and `~/.config/fish` do **not** reach it.
- [`features/home.nix`](modules/features/home.nix) *consumes* that exported package
  (`self.packages.${pkgs.system}.shell`) and does the three lines of system wiring above
  (`systemPackages` + `environment.shells` + `users.users.peter.shell`).

So "install into `systemPackages`" happens in the **consuming** NixOS module, not in the package
definition. (nix-wrapper-modules automates exactly this with its `.install` submodule +
`asSystemDefault`; we do it by hand because we consume the raw `.wrap` package.)

**Why all three lines, and why not `programs.fish`** (this is subtle and cost real debugging):
NixOS's `toShellPath` (`nixos/lib/utils.nix`) rewrites a *shell package* used as
`users.users.<n>.shell` to `/run/current-system/sw${shellPath}` (i.e. `…/sw/bin/fish`) — it does
**not** point at the store path. So the login shell only becomes the wrapper if the wrapper is
what lives at that profile path, which is why the wrapper must be in `environment.systemPackages`.
`programs.fish.enable` is deliberately **off**: it would put *plain* fish into
`environment.systemPackages`, both colliding with the wrapper and (if it won) shadowing it at
`…/sw/bin/fish`. This mirrors how the nix-wrapper-modules zsh example works (`asSystemDefault` +
the wrapper's `.install` module, which just adds the wrapper to `systemPackages`). A corollary:
because the wrapped fish runs with `--no-config`, it won't pick up fish's default colour theme or
NixOS's `/etc/fish` env setup — the wrapper sets `fish_color_*` itself and inherits env from the
(graphical) session.

## Adding things (recipes)

- **New CLI/GUI package for peter:** add it to the `home.packages` list in
  [`packages.nix`](modules/features/packages.nix).
- **New Home Manager program config:** create `modules/features/<name>.nix` setting
  `flake.homeManagerModules.<name> = { ... }: { programs.<name> = { ... }; };`, then add
  `self.homeManagerModules.<name>` to the `imports` in [`home.nix`](modules/features/home.nix).
- **New runnable/wrapped program:** create a file with
  `perSystem = { pkgs, ... }: { packages.<name> = inputs.wrapper-modules.wrappers.<x>.wrap { ... }; };`.
  It's immediately available as `nix run .#<name>`.
- **New system-level config:** `flake.nixosModules.<name>`, then import it in
  `configuration.nix`.
- **Keep something across reboots:** add it to
  [`hosts/fw_13/persistence.nix`](modules/hosts/fw_13/persistence.nix) (see below).
- **Allow a website:** add it to `allowlist` in [`browser.nix`](modules/features/browser.nix).
- The **name** in `flake.<kind>.<name>` / `packages.<name>` is the merge/lookup key. It does not
  need to match the filename, but keep them aligned for sanity.

## Building & validating

Because this is a **git flake, Nix only sees tracked files** — `git add` new/changed files
before building or they'll be invisible (`does not provide attribute ...`).

- Fast eval (catches most module errors without building):
  `nix eval .#nixosConfigurations.myMachine.config.system.build.toplevel.drvPath`
- Build the runnable shell: `nix build .#shell` then `./result/bin/fish`.
- Build the whole system without switching:
  `nix build .#nixosConfigurations.myMachine.config.system.build.toplevel`
- Apply: `sudo nixos-rebuild switch --flake ~/Sync/nixos/#myMachine` (aliased to `rebuild`).

- `nix flake check`
- **Boot the real disk layout in a VM** (disko builds the LUKS+btrfs image; the passphrase is
  `disko`, and both `peter` and `root` log in with password `test`, set by `virtualisation.vmVariantWithDisko` in
  `configuration.nix`):
  `nix run .#nixosConfigurations.myMachine.config.system.build.vmWithDisko`
  Use this to test rollback/persistence changes: touch files, reboot, and see what survived.
  The terminal you launch from is the VM's *serial* console (text only). The desktop is
  in the QEMU window (virtio-vga-gl), where tuigreet appears; log in there to start niri.
  Super reaches the guest only while QEMU holds the keyboard: hover the window
  (`grab-on-hover`), or press Ctrl+Alt+G to grab or release.

Prefer an eval or `build` before suggesting `switch`. A successful build of the toplevel
includes the Home Manager generation, where HM modules are actually rendered, so it catches
collisions and assertions that plain eval misses.

## Ephemeral root & persistence

- **Disk** ([`disko.nix`](modules/hosts/fw_13/disko.nix)): GPT on the NVMe *by-id* (never
  `/dev/sdX`; the external backup SSD must be unreachable). It has a 1G ESP and LUKS
  `cryptroot` containing btrfs subvolumes `@root` (/), `@nix`, `@persist`
  (`neededForBoot`) and `@swap` (8G swapfile). disko also generates the `fileSystems`, which
  is why `hardware.nix` has no UUIDs.
- **Wipe** ([`rollback.nix`](modules/hosts/fw_13/rollback.nix)): a systemd-initrd service
  runs before `sysroot.mount`. It moves `@root` to `old_roots/<timestamp>` and creates a
  fresh empty `@root`. It also deletes old roots after 14 days, recursing into nested
  subvolumes. `/home` is inside `@root`, so it is wiped too. To recover a forgotten file:
  `sudo mkdir -p /tmp/btrfs && sudo mount -o subvol=/ /dev/mapper/cryptroot /tmp/btrfs`, then
  `ls /tmp/btrfs/old_roots`. (`/mnt` does not exist on a fresh root.)
- **Whitelist** ([`persistence.nix`](modules/hosts/fw_13/persistence.nix)):
  nix-community/preservation, the successor to impermanence. It needs
  `boot.initrd.systemd.enable`, and generates mount units instead of activation scripts.
  System paths are absolute; `users.peter` paths are relative to `~`.
  - **When adding a path**, copy its current contents into `/persist/<path>` *before*
    rebooting. Otherwise the bind mount starts empty.
  - **Parent dirs** of persisted user paths need a `systemd.tmpfiles` entry. Without one
    they're created `root:root`; see the existing ones for `~/.config`, `~/.local` and so
    on.
  - **`/etc/machine-id`** is symlinked, with a firstboot seed and a
    `systemd-machine-id-commit` override. This is preservation's "firstboot" recipe; don't
    simplify it to a bind mount.
- **Passwords**: `users.mutableUsers = false` and `hashedPasswordFile =
  /persist/secrets/peter.hash`. `passwd` changes would be wiped, so create the hash with
  `mkpasswd -m yescrypt | sudo tee /persist/secrets/peter.hash`.
- **GitHub runner**: uses `DynamicUser`, so its registration lives in
  `/var/lib/private/github-runner/…` and its token in `/var/lib/github-runner/`. Both are
  whitelisted.
- **Backups**: `backup` (fish alias) runs restic of `/persist` to the external SSD's repo at
  `/run/media/peter/backup/restic`. Everything worth keeping is under `/persist` by
  construction.
  Nothing automounts drives, so mount the SSD by hand first. It's an ext4 partition labelled
  `backup` (check with `lsblk -f`):
  `sudo mkdir -p /run/media/peter/backup && sudo mount /dev/disk/by-label/backup /run/media/peter/backup`.
  Unmount with `sudo umount /run/media/peter/backup`. If that says "target is busy", `cd` out of it.
  The old Plasma install's home folder is in the snapshot tagged `pre-minimal`
  (`export RESTIC_REPOSITORY=/run/media/peter/backup/restic`, then `sudo -E restic snapshots`).

### (Re)install

The full walkthrough, including the backup checks and first-boot checks, is in
[`INSTALL.md`](INSTALL.md). In short:

1. Boot a NixOS installer and run
   `sudo nix run github:nix-community/disko/latest -- --mode destroy,format,mount --flake github:Peeda/nixos#myMachine`.
   It asks for the LUKS passphrase.
2. Restore the whitelisted paths from the restic backup into `/mnt/persist/<same path>`,
   `chown -R 1000:100 /mnt/persist/home/peter`, and write
   `/mnt/persist/secrets/peter.hash`.
3. Run `sudo nixos-install --flake github:Peeda/nixos#myMachine --no-root-passwd`.

## Gotchas

- Don't reintroduce `home-manager.users.peter.*` inside feature files — keep HM features
  user-agnostic (`programs.*` directly) and let `home.nix` do the wiring.
- Anything configured through a GUI, or written to `~`, is gone after a reboot unless its
  path is whitelisted. This is the point of the branch; when something "forgets" its
  settings, check `persistence.nix` first.
- The wrapped `shell` must bundle its own tools via `runtimePkgs`; relying on the host's
  packages would break portability (`nix run` on another machine).
