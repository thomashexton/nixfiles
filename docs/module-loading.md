# Module loading and composition

This repository has separate discovery and selection graphs. Treating them as
one import hierarchy makes the configuration harder to trace.

## Discovery

`flake.nix` calls `flake-parts.lib.mkFlake` with the result of
`import-tree ./modules`. Import-tree discovers every `.nix` file below
`modules/`, except paths containing `/_`, and supplies them as peer flake-parts
modules.

```mermaid
flowchart LR
    Flake["flake.nix"] --> ImportTree["import-tree ./modules"]
    ImportTree --> Core["core and formatter modules"]
    ImportTree --> Features["feature modules"]
    ImportTree --> Hosts["host constructors"]
```

File location does not select a host or impose evaluation order. Core modules,
features, and host constructors are discovered together. Host-local files such as
`modules/hosts/hxtn/_hardware-configuration.nix` and `_audio.nix` are skipped by
import-tree and imported explicitly by the `hxtn` host constructor.

## When to use an underscore

Use a normal filename for a top-level feature module, for example
`programs/firefox.nix`, which contributes to `nixos.workstation`.
Use `_` for a helper that must be imported explicitly into another module layer.
For example, `core/_mouse.nix` directly sets `services.libinput` and is imported
inside `nixos.workstation` in `core/nixos.nix`. Loading it automatically at the
flake-parts layer would put NixOS options in the wrong module system.

The underscore is an import-tree convention, not Nix syntax, and does not mean
new, private, disabled, or host-specific. A helper only takes effect when its
explicit importer is selected. Non-Nix assets such as JSON need no underscore.

## Selection

`modules/core/options.nix` declares the permitted `darwin.*`, `nixos.*`, and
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
  `modules/programs/`, then contribute it to the profiles that need it.
- Put shared desktop capabilities in `modules/desktop/` and platform foundations
  in `modules/core/`.
- Change a host's selected capabilities in its file under `modules/hosts/`.
- Keep machine identity, boot, hardware, and state-version values in the host
  constructor.
- Declare a new profile in `modules/core/options.nix` only for a capability that
  hosts must be able to select independently.

The configuration files are the source of truth for the current profile and
host membership; this document intentionally does not duplicate exhaustive
profile matrices.

## Trace Firefox

1. Import-tree discovers `modules/programs/firefox.nix`.
2. It contributes `programs.firefox.enable = true` to `nixos.workstation`.
3. `modules/hosts/hxtn/hxtn.nix` selects `config.nixos.workstation`.
4. NixOS evaluates the selected modules and enables Firefox on `hxtn`.

Zen follows the user-configuration route: `modules/programs/zen.nix` contributes to
`home.workstation`; `core/nixos.nix` and `core/darwin.nix` connect their workstation
profiles to that Home Manager profile. All three current hosts select workstation.

A feature file owns its installation, settings, and dependencies, including Homebrew
casks, App Store installs, and required taps. Programs with only an installation
declaration still have their own file. `modules/core/homebrew.nix` owns shared Homebrew
behavior. A profile states which group receives each feature. A host owns machine-specific values, such as the RØDECaster identifiers,
Logitech keyboard mapping, and network interface name. Moving files between directories
does not change their profile membership.

Hyprland contributes the compositor configuration; browser and NetworkManager setup
come from the workstation profile. Select both when using that desktop on a host.
