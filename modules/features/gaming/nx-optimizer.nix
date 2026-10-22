{ ... }:

{
  nixos.gaming =
    { pkgs, ... }:
    let
      version = "3.2.0";
      executable = pkgs.fetchurl {
        url = "https://github.com/MaxLastBreath/nx-optimizer/releases/download/manager-${version}/NX.Optimizer.${version}.AppImage";
        hash = "sha256-a29nCz9KbGFd2vhrMMMUUycKrWqIPCBEO7tFoyaxdNg=";
      };

      nxOptimizer = pkgs.symlinkJoin {
        name = "nx-optimizer-${version}";
        paths = [
          (pkgs.writeShellApplication {
            name = "nx-optimizer";
            text = ''
              app="$HOME/.local/share/nx-optimizer/${version}/NX.Optimizer.AppImage"
              if [ ! -x "$app" ]; then
                install -D -m 755 ${executable} "$app"
              fi
              exec ${pkgs.steam-run}/bin/steam-run "$app" "$@"
            '';
          })
          (pkgs.makeDesktopItem {
            name = "nx-optimizer";
            desktopName = "NX Optimizer";
            exec = "nx-optimizer";
            icon = "applications-games";
            categories = [ "Game" ];
          })
        ];
        meta = {
          description = "Switch game mod manager and optimizer";
          homepage = "https://github.com/MaxLastBreath/nx-optimizer";
          license = pkgs.lib.licenses.unfree;
          platforms = [ "x86_64-linux" ];
          mainProgram = "nx-optimizer";
        };
      };
    in
    {
      environment.systemPackages = [ nxOptimizer ];
    };
}
