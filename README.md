# NixOS configurations

NixOS and Home Manager configurations for several machines, built from one flake.

## Layout

| Path | Purpose |
|---|---|
| `flake.nix` | Inputs, and the outputs: hosts, packages, shells, formatter and checks |
| `lib/` | Host discovery and flake checks |
| `shells/` | Shared development shells, loaded per project with direnv |
| `packages/` | Packages of this flake: the Hearth shell, its cursor theme and the `update-system` command |
| `hosts/<name>/` | One folder per machine: hardware, feature toggles and machine-specific settings. The folder name is the host name |
| `modules/base/` | Settings every machine gets: boot, file systems, snapshots, nix, networking, locale, packages, user |
| `modules/desktop/` | Desktop selection via `custom.desktop`, and the specialisations every host gets |
| `modules/features/` | Opt-in features toggled per host |
| `home/<user>/` | Home Manager configuration for the primary user, including git and Plasma settings |

## Rebuilding

The flake path is preconfigured for nh, so commands run from anywhere.

- `nh os build` builds the configuration for the current host and shows a package diff.
- `nh os switch` builds and activates it immediately.
- `nh os boot` builds it and makes it the default for the next boot.

Use `boot` and reboot instead of `switch` when a change adds or removes the desktop or display manager, so the running session is not restarted underneath you.

`update-system` updates everything and builds the result. Run `nh os switch` afterwards. It uses 4 threads; `update-system --cores 8` uses more.

Umbriel comes from the `hearth` branch of [a fork](https://github.com/DutchyD/umbriel), which adds the commands and pointer events with which Hearth tiles windows. `update-system` moves that branch onto the latest Umbriel and pushes it once the whole system builds. It needs a checkout of the fork next to this one, on the branch `hearth`, with the original repository as the remote `upstream`. If anything fails, the fork and `flake.lock` stay as they were. If the branch conflicts with the latest Umbriel, resolve it as the command says and run it again; git remembers the resolution when `rerere.enabled` is set in the checkout.

`nix flake update` alone updates the other inputs, but keeps Umbriel at the version the fork was last moved to.

Old generations are cleaned weekly. The five newest, and anything from the last seven days, are always kept and stay selectable in the boot menu. The Nix store is deduplicated weekly.

## Features

Each host enables what it needs in its `default.nix` under `custom`:

| Option | Effect |
|---|---|
| `custom.development.enable` | direnv with nix-direnv, for loading the shared development shells |
| `custom.docker.enable` | Docker daemon, `docker` group for the primary user, and firewall trust for the Docker bridges |
| `custom.gaming.enable` | Steam with Proton-GE, GameMode, gamescope and game launchers, on boot entries with a desktop |
| `custom.nixLd.enable` | nix-ld for binaries not built by Nix, with its default libraries plus those the browsers Playwright downloads need |

Other options:

| Option | Default |
|---|---|
| `custom.user.name` | `dutchy` |
| `custom.flakePath` | `Projects/GitHub.com/DutchyD/personal-nixos-flake` in the primary user's home |

## Desktop and specialisations

Every host boots [Umbriel](https://github.com/noctalia-dev/umbriel) by default: the Umbriel Wayland compositor behind Noctalia Greeter on greetd, with the Noctalia shell and the [Luciole](https://github.com/noctalia-dev/luciole) file manager. Every host also has a `plasma` specialisation that runs KDE Plasma 6 behind SDDM instead. Pick it in the boot menu. Desktop applications in Home Manager follow the same choice.

[Hearth](https://github.com/DutchyD/personal-app-shell) runs on top of Umbriel as the user service `hearth`. It starts at login and restarts when it crashes; its log is in `journalctl --user -u hearth`.

- To update it, push the changes, then run `nix flake update hearth` and `nh os switch`.
- To try a development build, run `systemctl --user stop hearth` and start the build from the project folder. The keybinds reach whichever Hearth is running. Afterwards, run `systemctl --user start hearth`.

Its repository is private, so building a host with Umbriel needs a GitHub login that can read it: run `gh auth login` once. nh evaluates the flake as the current user and finds that login; root does not have it.

The specialisations shared by all hosts are declared in `modules/desktop/default.nix`. Host folders only hold what is specific to that machine, such as mini-driver's greeter output, which matches its monitor.

To add a console-only boot entry to a host, set `custom.desktop` to `"none"` inside `specialisation.<name>.configuration` in that host's `default.nix`. Never set `custom.desktop` outside a specialisation. Doing so conflicts with any specialisation that sets it.

Plasma settings that should be the same on every machine are declared with plasma-manager in `home/<user>/plasma.nix`: global theme, virtual desktops, screen locking, mouse acceleration and default applications. Only the declared settings are managed; anything changed in System Settings that is also declared there is reset on the next rebuild. To capture new settings, run `nix run github:nix-community/plasma-manager#rc2nix` and copy the relevant lines.

To support another desktop environment, add its name to the `custom.desktop` option in `modules/desktop/default.nix`, and add a module next to it that is active only for that value and brings its own display manager.

## Development shells

Native libraries that projects need at runtime live in shared shells under `shells/`, not in the system configuration. A project opts in with a one-line `.envrc`:

| Shell | For |
|---|---|
| `dotnet-desktop` | Avalonia and SkiaSharp desktop apps on .NET 10, including OpenAL audio |
| `php` | PHP projects: the PHP interpreter and Composer |

In the project folder, create `.envrc` containing `use flake ~/Projects/GitHub.com/DutchyD/personal-nixos-flake#dotnet-desktop`, then run `direnv allow` once. Entering the folder loads the shell; leaving it unloads it. `.envrc` and `.direnv/` are ignored globally by git, so they stay out of project repositories.

Projects that need nothing beyond the plain SDK, such as web APIs, need no shell; `dotnet` is installed for the user.

Playwright needs no shell. On hosts with `custom.nixLd.enable`, the Chromium and Firefox builds it downloads to `~/.cache/ms-playwright` run as on any other Linux, for any Playwright version. WebKit does not: its Linux build expects Ubuntu library versions that nixpkgs does not ship.

Rider started from the desktop does not see direnv. Either install a direnv plugin from the JetBrains marketplace, or start Rider from a terminal inside the project.

To add a shell, create a file in `shells/` and list it in `shells/default.nix`. To give a project extra libraries, add a new shell rather than growing an existing one.

## Adding a host

1. Create `hosts/<name>/`. The folder name becomes the configuration name. Only host folders belong in `hosts/`.
2. On the machine, run `nixos-generate-config --show-hardware-config > hosts/<name>/hardware-configuration.nix`. Remove the generated header comment.
3. Add `hosts/<name>/default.nix`. It imports the hardware file and sets the `custom` feature toggles and `system.stateVersion`. The host name comes from the folder name. Copy an existing host as a starting point.
4. Run `git add` on the new folder. Flakes only see files tracked by git.
5. For the first install, run `gh auth login`, because the Hearth repository is private. Then run `nixos-rebuild boot --flake .#<name> --sudo` as the normal user. After that, use nh.

Every host is expected to use btrfs with `/`, `/home` and `/nix` as separate mounts, as `nixos-generate-config` produces for the existing machines. Compression and snapshots depend on that layout.

## File systems and snapshots

All btrfs mounts use zstd compression. Existing files stay uncompressed until rewritten; `sudo btrfs filesystem defragment -r -czstd /` compresses them once. The file system is scrubbed monthly.

`/home` is snapshotted hourly with snapper, keeping 24 hourly, 7 daily and 4 weekly snapshots. Snapshots are browsable at `/home/.snapshots/<number>/snapshot`. To list them, run `snapper -c home list`. To restore a file, copy it back from the snapshot folder. Deleted files keep using disk space until the snapshots that contain them expire.

## Formatting and checks

- `nix fmt` formats every Nix file.
- `nix flake check` evaluates every host, verifies formatting, and verifies that Plasma is present by default and absent when another desktop is selected.

## Notes

- The source files contain no comments by convention.
- Git is configured through Home Manager. `~/.gitconfig` is read after it and overrides it, so that file should not exist.
- OpenSSH runs with its default settings, which permit password authentication.
