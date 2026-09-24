# How the configuration loads

A **host** is a computer, such as `hxtn`.
A **module** is a Nix file that supplies configuration.
A **profile** is a named group of settings, such as `nixos.workstation`.
A **feature** is software or a function, such as Firefox or audio.

## Load files, then select profiles

[flake.nix](../flake.nix) uses `import-tree` to load all `.nix` files under `modules/`.
Each file uses the same module format. No filename needs an underscore prefix.

Loading a file does not install its software on all hosts.
Feature modules add settings to profiles. Each host selects the profiles it needs.
The folder name does not select the host.

[modules/options.nix](../modules/options.nix) defines the shared profile names.
Profiles do not include other profiles because their names are similar.
For example, `darwin.personal` does not automatically include `darwin.base`.

## Follow Firefox to hxtn

1. Open [firefox.nix](../modules/features/firefox.nix).
   It sets `nixos.workstation.programs.firefox.enable = true`.
2. Open [hxtn.nix](../modules/hosts/hxtn/hxtn.nix).
   Its `modules` list includes `config.nixos.workstation`.
3. Run `just validate hxtn` to build the configuration without applying it.
4. Run `just switch` on hxtn to apply the configuration.

## Follow user settings

Home Manager controls user settings and user packages.

[zen.nix](../modules/features/zen.nix) adds Zen to `home.workstation`.
[modules/nixos.nix](../modules/nixos.nix) includes `home.workstation` in `nixos.workstation` through Home Manager.
Thus, hxtn receives Zen when it selects `nixos.workstation`.
[modules/darwin.nix](../modules/darwin.nix) makes the same connection for macOS.

## Select a file to change

- Put shared features in `modules/features/`. Keep each program's installation and settings together.
- Put settings for one host in `modules/hosts/<host>/`.
- Change a host's profile list in its host file, such as `hosts/hxtn/hxtn.nix`.
- Keep shared profile definitions in `modules/options.nix`.

The hardware, audio, keyboard, and Swiftpoint files for hxtn add settings to `nixos.hxtn`.
[hxtn.nix](../modules/hosts/hxtn/hxtn.nix) defines and selects that profile.

[hardware.nix](../modules/hosts/hxtn/hardware.nix) contains generated hardware settings inside a `nixos.hxtn` module.
If you generate new hardware settings, replace the inner settings. Keep the outer `nixos.hxtn` module.
