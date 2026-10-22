# nixfiles

NixOS and nix-darwin host configurations managed with flakes and Home Manager.

## Hosts

| Host | Platform | Selected profiles |
| --- | --- | --- |
| `hxtn` | `x86_64-linux` | `nixos.base`, `nixos.workstation`, `nixos.personal`, `nixos.gaming`, `nixos.plasma`, `nixos.deskflowServer`, `nixos.remoteAccess`, `nixos.hxtn` |
| `mac-mini` | `aarch64-darwin` | `darwin.base`, `darwin.workstation`, `darwin.personal` |
| `macbook-pro` | `aarch64-darwin` | `darwin.base`, `darwin.workstation` |

`hxtn` uses Plasma and the `nixos-unstable` branch through its own
`nixpkgs-hxtn` and `home-manager-hxtn` inputs. The Macs keep their existing
stable inputs. A Hyprland profile is available but no host selects it.

## Architecture

- `flake.nix` declares inputs and passes `modules/` to flake-parts through
  import-tree.
- Every `.nix` file under `modules/` is loaded as a peer flake-parts module.
- Feature modules contribute NixOS, nix-darwin, or Home Manager configuration
  to the profiles declared in `modules/options.nix`.
- Files under `modules/hosts/` construct host outputs by selecting system
  profiles. Those system profiles import the required Home Manager profiles.
- Host-local feature files contribute to `nixos.hxtn`, declared and selected
  in `modules/hosts/hxtn/hxtn.nix`.
- Hardware settings live alongside other host features in
  `modules/hosts/hxtn/hardware.nix`, contributing to the same `nixos.hxtn` profile.

The folders organise responsibilities; they do not select profiles:

```text
modules/
  options.nix          # Shared profile declarations
  nixos.nix            # NixOS profile wiring and foundations
  darwin.nix           # macOS profile wiring and foundations
  home.nix             # Shared Home Manager foundations
  unstable-overlay.nix
  features/            # Reusable capabilities, installations, and settings
  hosts/               # Machine selection, hardware, and device features
```

Put reusable behavior in a feature module and assign it to the narrowest
existing profile that needs it. Keep host identity, state versions, boot
configuration, and hardware-specific values in the host module. Add a profile
only when it represents a capability that hosts need to select independently.

Profile membership lives inside feature files, not in their filenames or folders:
`firefox.nix` contributes to `nixos.workstation`, and `hxtn` selects that profile.
There is no catch-all `workstation.nix`. Small platform settings such as NetworkManager
and nix-ld live in `nixos.nix`; they do not need separate feature files.
Each program owns its installation and settings in its feature file, including
Homebrew casks, App Store installs, and required taps. A file containing only an
installation declaration is fine. `homebrew.nix` owns shared Homebrew behavior.

- `base`: system/user foundations, Nix, shells, and package-manager wiring.
- `workstation`: interactive applications and shared desktop capabilities.
- `personal`: additional applications and preferences excluded from the work MacBook.
- `home.darwin`: macOS-specific user configuration, imported by Darwin workstations.

See [Module loading and composition](docs/module-loading.md) for the distinction
between automatic file discovery and profile selection.

Home Manager is embedded in both the NixOS and nix-darwin builds. Apply this
repository through the system configuration; do not run `home-manager switch`.

## Use

```console
just fmt                 # format Nix files
just fmt-check           # check formatting without changing files
just check               # run flake checks
just validate hxtn       # build a NixOS host without activating it
just validate mac-mini   # build a nix-darwin host without activating it
just switch              # activate the configuration for the current host
```

To update package versions on `hxtn`, run these from its `~/nixfiles` checkout:

```console
nix flake update nixpkgs-hxtn home-manager-hxtn
just validate hxtn  # build without activation
just switch         # activate; prompts for sudo
```

`flake.nix` selects the sources/branches; `flake.lock` records their exact revisions.
Updating the lock file does not change the running system. Switching without updating
uses the locked versions. The command above updates only the hxtn package inputs.
`nix flake update nix-citizen` updates its Star Citizen integration separately.
`just update` refreshes all inputs, including the Mac inputs. Explicit commit pins stay pinned.
Commit and sync the updated lock file to preserve these revisions.
After a desktop upgrade, reboot to start the new KWin and portal services.

Steam-managed games and official Proton versions update through Steam. GE-Proton in
`programs.steam.extraCompatPackages` updates through Nix. Custom compatibility tools
manually installed in Steam's `compatibilitytools.d` are outside this update process.

On a new Mac, install Nix before cloning this repository. The first activation
must bootstrap nix-darwin because `darwin-rebuild` is not yet installed:

```console
nix run nixpkgs#just -- bootstrap mac-mini
```

Use `macbook-pro` instead when bootstrapping that host. Later activations use
`just switch`.

## Operational constraints

Tracked application configuration that must remain writable is linked to
mutable files in this repository with `mkOutOfStoreSymlink`; editing either
side changes the tracked file. Declarative files that applications do not
rewrite remain backed by the Nix store.

`hxtn` backports [SDDM #2212](https://github.com/sddm/sddm/pull/2212).
When its last output disappears, the unpatched greeter exits with status 0.
SDDM then stops the compositor and leaves the console visible while its service
still reports active. The backport keeps the greeter alive so it can handle
outputs returning. Restarting SDDM restored login on hxtn; reboot recovery with
the backport still needs validation.

Keep the SDDM package override in `modules/hosts/hxtn/hxtn.nix` and
`modules/hosts/hxtn/hxtn-sddm-keep-greeter.patch` through refactors and input
updates. The upstream PR is already merged, but both the stable and unstable
packages checked on 2026-10-22 use SDDM 0.21.0 without it. Remove both local
pieces only after the pinned package includes the fix: its greeter startup
must call `setQuitOnLastWindowClosed(false)`. Confirm this in the packaged
source or applied patches, then verify boot and monitor reconnection on hxtn.
Updating `flake.lock` or seeing the upstream PR marked merged is not sufficient.

The kernel package override also sets `DEPMOD=true` for Star Citizen's v4l2loopback module.
This avoids a metadata collision before NixOS generates the combined module metadata.
Remove this workaround after the pinned package builds without duplicate depmod files.

Deskflow's application settings and generated server layout are intentionally
mutable tracked files under `modules/features/deskflow/`. TLS keys, certificates, and
trusted fingerprints remain untracked runtime state.

Deskflow 1.27 supports persistent InputCapture permission through the desktop portal.
The hxtn package uses libportal 0.11 with Plasma 6.8 and xdg-desktop-portal 1.22.1.
The feature module overrides libportal until nixpkgs provides version 0.11 or later.
Deskflow keeps the portal restore token in its untracked state file.

After activation, reboot into the new desktop. Approve the first Deskflow capture request.
If the dialog offers a remember choice, select it. Restart Deskflow to verify that the permission persists.
Permission persistence still needs this runtime check on hxtn.

On Wayland, Deskflow keeps `wl-clipboard` for its current clipboard configuration.
After portal clipboard support works on hxtn, remove the package and its `wlClipboard` setting.

Alacritty overrides `LC_ALL` because it exports the macOS system locale into
every shell it spawns, which SSH then forwards to hosts that lack that locale.
Remove the `LC_ALL` and `LANG` entries from `modules/features/alacritty/alacritty.toml`
once Alacritty stops setting `LC_ALL` on macOS.

The unselected Hyprland profile pins a matching Hyprland/XDPH pair to provide
the InputCapture support required by Deskflow. The pin can be removed when the
selected nixpkgs release provides a compatible pair.
