{
  config,
  inputs,
  lib,
  ...
}:

{
  options.nixos.hxtn = lib.mkOption {
    type = lib.types.deferredModule;
    default = { };
    description = "Device configuration specific to hxtn.";
  };

  config.flake.nixosConfigurations.hxtn = inputs.nixpkgs-hxtn.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      inputs.home-manager-hxtn.nixosModules.home-manager
      config.nixos.base
      config.nixos.workstation
      config.nixos.plasma
      config.nixos.personal
      config.nixos.gaming
      config.nixos.deskflowServer
      config.nixos.remoteAccess
      config.nixos.hxtn
      (
        { pkgs, ... }:
        {
          networking.hostName = "hxtn";
          networking.interfaces.enp14s0.wakeOnLan.enable = true;
          services.avahi.settings.server.allow-interfaces = [ "enp14s0" ];
          time.timeZone = "Australia/Sydney";
          i18n.defaultLocale = "en_AU.UTF-8";

          boot.loader.systemd-boot.enable = true;
          boot.loader.timeout = 10;
          boot.loader.efi.canTouchEfiVariables = true;

          boot.kernelPackages = pkgs.linuxPackages_7_2.extend (
            _final: prev: {
              # NixOS generates depmod metadata after combining all modules.
              # Skip the duplicate metadata from Star Citizen's virtual camera.
              v4l2loopback = prev.v4l2loopback.overrideAttrs (old: {
                makeFlags = old.makeFlags ++ [ "DEPMOD=true" ];
              });
            }
          );
          boot.kernelModules = [ "ntsync" ];
          boot.initrd.kernelModules = [ "amdgpu" ];
          boot.kernel.sysctl = {
            "vm.swappiness" = 10;
            "vm.max_map_count" = 2147483642;
          };

          zramSwap = {
            enable = true;
            algorithm = "zstd";
            memoryPercent = 25;
          };

          hardware = {
            amdgpu.overdrive.enable = false;
            graphics = {
              enable = true;
              enable32Bit = true;
            };
            bluetooth = {
              enable = true;
              powerOnBoot = true;
            };
          };

          # Keep until pinned SDDM includes https://github.com/sddm/sddm/pull/2212.
          services.displayManager.sddm.package = lib.mkForce (
            pkgs.kdePackages.sddm.override {
              sddm-unwrapped = pkgs.kdePackages.sddm.unwrapped.overrideAttrs (old: {
                patches = old.patches ++ [ ./hxtn-sddm-keep-greeter.patch ];
              });
            }
          );

          users.users.thomashexton = {
            isNormalUser = true;
            extraGroups = [
              "wheel"
              "networkmanager"
            ];
            shell = pkgs.fish;
            openssh.authorizedKeys.keys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAWmZ5MK+XXYlgK7u7RrRxZAThUFN6DUjbcWBBTZ5Pxr hxtn"
            ];
          };

          system.stateVersion = "25.05";
        }
      )
    ];
  };
}
