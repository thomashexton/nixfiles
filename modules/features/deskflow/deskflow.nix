{
  darwin.workstation.homebrew = {
    taps = [ "deskflow/tap" ];
    casks = [ "deskflow" ];
  };

  # Deskflow otherwise uses different state directories depending on whether
  # Finder or a shell with XDG_CONFIG_HOME launches it. Keep one mutable set of
  # settings, TLS certificates, and trusted fingerprints for both launch paths.
  home.darwin =
    { config, ... }:
    {
      home.file."Library/Deskflow" = {
        force = true;
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/Deskflow";
      };
    };

  nixos.deskflowServer =
    { lib, pkgs, ... }:
    let
      # InputCapture persistence needs the newer libportal API. Use the packaged
      # library automatically once nixpkgs includes 0.11 or later.
      libportal =
        if lib.versionAtLeast pkgs.libportal.version "0.11.0" then
          pkgs.libportal
        else
          pkgs.libportal.overrideAttrs (_old: {
            version = "0.11.0";
            src = pkgs.fetchFromGitHub {
              owner = "flatpak";
              repo = "libportal";
              tag = "0.11.0";
              hash = "sha256-9p1YniRgPxHGaV8hRwIyYaIrXDcXboq3kKHZ6xrJn70=";
            };
            # The old Qt 6.9 compatibility patch is included upstream.
            patches = [ ];
          });
    in
    {
      home-manager.users.thomashexton =
        { config, ... }:
        {
          xdg.configFile."Deskflow/Deskflow.conf" = {
            force = true;
            source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixfiles/modules/features/deskflow/Deskflow.conf";
          };

          xdg.configFile."Deskflow/deskflow-server.conf" = {
            force = true;
            source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixfiles/modules/features/deskflow/deskflow-server.conf";
          };
        };

      environment.systemPackages = [
        (pkgs.deskflow.override { inherit libportal; })
        pkgs.wl-clipboard # Remove once Deskflow uses portal clipboard support.
        pkgs.qt6.qtsvg # Deskflow's tray icon otherwise fails to render.
      ];

      networking.firewall.allowedTCPPorts = [ 24800 ];

      # Keep the Deskflow server reachable when unattended.
      systemd.targets.sleep.enable = false;
      systemd.targets.suspend.enable = false;
      systemd.targets.hibernate.enable = false;
      systemd.targets.hybrid-sleep.enable = false;
    };
}
