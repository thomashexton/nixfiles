# Module loading and composition

This repository has separate discovery and selection graphs. Treating them as
one import hierarchy makes the configuration harder to trace.

## Discovery

`flake.nix` calls `flake-parts.lib.mkFlake` with the result of
`import-tree ./modules`. Import-tree discovers every `.nix` file below
`modules/` and supplies them as peer flake-parts modules.

```mermaid
flowchart LR
    Flake["flake.nix"] --> ImportTree["import-tree ./modules"]
    ImportTree --> Core["profile wiring and formatter"]
    ImportTree --> Features["feature modules"]
    ImportTree --> Hosts["host constructors"]
```

File location does not select a host or impose evaluation order. Profile wiring,
features, and host constructors are discovered together. Every Nix file in this
tree uses the same top-level module format; no underscore prefixes are needed.

Shared mouse settings in `modules/features/mouse.nix` contribute to
`nixos.workstation`. The audio, keyboard, and Swiftpoint files under
`modules/hosts/hxtn/` contribute to the host-local `nixos.hxtn` profile, declared
and selected in `hxtn.nix`.

`modules/hosts/hxtn/hardware.nix` wraps generated NixOS hardware settings in a
`nixos.hxtn` contribution, so it loads like every other file. When regenerating
hardware settings, replace the inner NixOS module and preserve that wrapper.

## Selection

`modules/options.nix` declares the permitted `darwin.*`, `nixos.*`, and
`home.*` deferred-module profiles. Feature modules merge configuration into
those profiles. Host constructors select system profiles, and the selected
system profiles import the Home Manager profiles they require.

```mermaid
flowchart LR
    Features["feature contributions"] --> Profiles["deferred profiles"]
    Profiles --> System["selected darwin.* or nixos.* profiles"]
    System --> Home["imported home.* profiles"]
    System --> Host["darwinSystem or nixosSystem"]
    Home --> Host
```

Hosts never select `home.*` profiles directly. Profile names are independent
labels rather than an inheritance hierarchy: selecting `darwin.personal`, for
example, does not implicitly select `darwin.base`.

## Placing changes

- Add reusable application or service behavior to a feature module under
  `modules/features/`, then contribute it to the profiles that need it.
- Keep reusable capabilities together in `modules/features/`; profile declarations
  and platform wiring live directly under `modules/`.
- Change a host's selected capabilities in its file under `modules/hosts/`.
- Keep machine identity, boot, hardware, and state-version values in the host
  constructor.
- Declare a new profile in `modules/options.nix` only for a capability that
  hosts must be able to select independently.

The configuration files are the source of truth for the current profile and
host membership; this document intentionally does not duplicate exhaustive
profile matrices.

## Trace Firefox

1. Import-tree discovers `modules/features/firefox.nix`.
2. It contributes `programs.firefox.enable = true` to `nixos.workstation`.
3. `modules/hosts/hxtn/hxtn.nix` selects `config.nixos.workstation`.
4. NixOS evaluates the selected modules and enables Firefox on `hxtn`.

Zen follows the user-configuration route: `modules/features/zen.nix` contributes to
`home.workstation`; `nixos.nix` and `darwin.nix` connect their workstation
profiles to that Home Manager profile. All three current hosts select workstation.

A feature file owns its installation, settings, and dependencies, including Homebrew
casks, App Store installs, and required taps. Programs with only an installation
declaration still have their own file. `modules/features/homebrew.nix` owns shared Homebrew
behavior. A profile states which group receives each feature. A host owns machine-specific values, such as the RØDECaster identifiers,
Logitech keyboard mapping, and network interface name. Moving files between directories
does not change their profile membership.

Hyprland contributes the compositor configuration; browser and NetworkManager setup
come from the workstation profile. Select both when using that desktop on a host.
