# CLAUDE.md

Guidance for working in this repository. This is a personal NixOS configuration for a
Framework 13 (AMD) laptop, organized with the **dendritic pattern**. The pattern is the most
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
  Runnable with `nix run .#shell` / `nix run github:Peeda/nixconf#shell`.
- [`modules/features/niri.nix`](modules/features/niri.nix) → `packages.myNiri`, and
  [`modules/features/noctalia.nix`](modules/features/noctalia.nix) → `packages.myNoctalia`.

All use `inputs.wrapper-modules.wrappers.<program>.wrap { inherit pkgs; ... }`. Only some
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
[`zed.nix`](modules/features/zed.nix), [`nixvim.nix`](modules/features/nixvim.nix),
[`packages.nix`](modules/features/packages.nix).

They do nothing on their own — they must be imported into a real HM user (see `home.nix` below).

### 3. NixOS modules — `flake.nixosModules.<name>`
System-level configuration.
[`modules/features/desktop/plasma.nix`](modules/features/desktop/plasma.nix) enables SDDM +
Plasma 6 and (via plasma-manager) declaratively configures Plasma for peter. Host hardware and
the host aggregate live under [`modules/hosts/fw_13/`](modules/hosts/fw_13/).

## How a host is assembled

```
flake.nixosConfigurations.myMachine            # hosts/fw_13/default.nix
  └── self.nixosModules.myMachineConfiguration # hosts/fw_13/configuration.nix
        imports = [
          self.nixosModules.myMachineHardware  # hosts/fw_13/hardware.nix
          self.nixosModules.home               # features/home.nix
          self.nixosModules.plasma             # features/desktop/plasma.nix
        ];
```

- [`hosts/fw_13/configuration.nix`](modules/hosts/fw_13/configuration.nix) holds **only
  host/system config** (bootloader, networking, users, fonts, tmpfiles, …) plus those imports.
- [`features/home.nix`](modules/features/home.nix) is the **bridge** between the portable HM
  modules and the actual user. It imports the Home Manager NixOS module, sets `useGlobalPkgs` /
  `useUserPackages`, and wires the portable modules into peter:

  ```nix
  home-manager.users.peter = {
    imports = [
      self.homeManagerModules.ghostty
      self.homeManagerModules.git
      self.homeManagerModules.direnv
      self.homeManagerModules.zed
      self.homeManagerModules.nixvim
      self.homeManagerModules.packages
    ];
    home.stateVersion = "25.11";
  };
  ```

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
- Apply: `sudo nixos-rebuild switch --flake ~/nixos/#myMachine` (aliased to `rebuild`).

The Mac config evaluates fine *from Linux* as long as nothing is built, so check both hosts:

- `nix eval .#darwinConfigurations.myMac.system.drvPath`
- `nix eval .#darwinConfigurations.myMac.config.home-manager.users.peter.home.path.drvPath`
- `nix flake check --all-systems` (plain `nix flake check` silently skips darwin)

On the Mac, first run is `nix run nix-darwin -- switch --flake ~/nixos#myMac`; after that
`rebuild` resolves to `darwin-rebuild` (the alias in `shell/fish.nix` is platform-aware).

Prefer an eval or `build` before suggesting `switch`. A successful build of the toplevel
includes the Home Manager generation, which is where plasma-manager and HM modules are actually
rendered — so it catches collisions/assertions that plain eval misses.

## The macOS host

The flake builds a second host, `darwinConfigurations.myMac` (Apple Silicon, user `peter`),
from the same feature files. Three things make that work:

- **`flake.darwinModules`** is declared in `parts.nix` next to `homeManagerModules`, for the
  same reason: flake-parts declares neither, and without a declaration multiple files setting
  it fail to merge.
- **[`features/common.nix`](modules/features/common.nix) → `homeManagerModules.common`** is
  the shared HM profile — git, direnv, zed, ghostty, packages. Both bridges import it, so the
  hosts can't drift. `home.nix` adds the Linux-only extras on top (`nixvim`,
  `packages-linux`, `packages-gui`).
- **[`features/home-darwin.nix`](modules/features/home-darwin.nix) → `darwinModules.home`**
  is the darwin mirror of `home.nix`. It adds the darwin-only extras on top of `common` —
  currently [`darwin-keybindings.nix`](modules/features/darwin-keybindings.nix), which writes
  `~/Library/KeyBindings/DefaultKeyBinding.dict` to give Cocoa apps Ctrl+Backspace /
  Ctrl+Delete word deletion.

`packages.nix` is split three ways: `packages` (cross-platform CLI/dev, imported everywhere),
`packages-linux` (Linux-only tooling — note `vscode.fhs` *eval-errors* on darwin, it isn't
merely absent), and `packages-gui` (desktop apps, plus the firefox `configPath` override,
which is Linux-shaped). On the Mac, GUI apps come from `homebrew.casks` instead — that keeps
roughly 26 GiB of app closures out of the store and puts apps where macOS expects them.
Homebrew itself is installed by hand once; nix-darwin only drives it.

**The shell wiring differs from NixOS and this is deliberate.** `home.nix` can set
`users.users.peter.shell` because NixOS's `toShellPath` rewrites a shell package to
`/run/current-system/sw/bin/fish`. nix-darwin has no such rewrite, and `users.users.<n>` only
takes effect for users in `users.knownUsers` — which makes nix-darwin take ownership of an
account it didn't create. So `home-darwin.nix` sets `environment.shells` (nix-darwin writes
`/etc/shells` from it) and `users.users.peter.home` (home-manager reads the home directory from
there), but **not** `.shell`. Set the login shell once by hand:
`chsh -s /run/current-system/sw/bin/fish`. As on NixOS, `programs.fish.enable` stays off.

### Writing darwin-safe feature files

Every new feature file now has to answer "does this work on darwin?", and that's only checked
when the darwin config is evaluated — so eval both hosts (see Building & validating).

- Gate a `perSystem` output on the **`system` string**, not `pkgs.stdenv.hostPlatform`.
  flake-parts derives `pkgs` from `config`, so deciding what a module defines based on `pkgs`
  is circular and gives "infinite recursion". See [`niri.nix`](modules/features/niri.nix).
- Guard the **inner attrset**, not the module body. A conditional top-level shape defeats
  flake-parts' static heuristic for `perSystem.formatter` and errors with "could not determine
  statically that no formatter is defined".
- In an HM module, `pkgs.stdenv.hostPlatform.isDarwin` is fine — see
  [`ghostty.nix`](modules/features/ghostty.nix) (`package = null` on darwin, since `pkgs.ghostty`
  is Linux-only but the HM module still writes the config) and
  [`zed.nix`](modules/features/zed.nix) (`open` vs `xdg-open` in the typst preview task).
- `parts.nix` deliberately omits `x86_64-darwin`: nixpkgs 26.11 dropped support for it, so any
  perSystem output for that system fails to evaluate.

**Nix on the Mac:** the config assumes plain upstream Nix and manages `nix.*` itself. nix-darwin
aborts activation if it finds `/usr/local/bin/determinate-nixd` — that check is gated on
`nix.enable`, and the file is installed only by the Determinate *distribution*, not by upstream
Nix or by the DetSys installer's default vanilla mode. If Determinate is ever installed, set
`nix.enable = false` (making the `nix.*` tree inert) or add the `determinate` flake and use
`determinateNix.enable = true` to keep settings declarative.

## Gotchas

- Don't reintroduce `home-manager.users.peter.*` inside feature files — keep HM features
  user-agnostic (`programs.*` directly) and let `home.nix` do the wiring.
- plasma-manager settings in `plasma.nix` are **declarative**: changes made later in Plasma's
  System Settings GUI won't persist unless mirrored here. The touchpad entry is pinned to this
  laptop's device id, so it's host-specific by design.
- The wrapped `shell` must bundle its own tools via `runtimePkgs`; relying on the host's
  packages would break portability (`nix run` on another machine).
