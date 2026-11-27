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
          # RODECaster Video is already on the LAN. Its USB port is a control
          # gadget with a changing MAC, so NetworkManager must ignore it.
          networking.networkmanager.unmanaged = [ "interface-name:enp16s0u*" ];
          services.udev.extraRules = ''
            SUBSYSTEM=="net", ACTION=="add|change", ENV{ID_VENDOR_ID}=="19f7", ENV{ID_MODEL_ID}=="006d", ENV{NM_UNMANAGED}="1"
          '';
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
          # amdgpu advertises RGBA8888 (RA24) and then rejects it. KWin picks it
          # at random and the HDMI modeset fails. Drop it from the plane lists
          # until the driver actually accepts the format.
          # https://gitlab.freedesktop.org/drm/amd/-/work_items/5339
          boot.kernelPatches = [
            {
              name = "amdgpu-drop-unsupported-ra24";
              patch = ./ra24-fix.patch;
            }
          ];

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
