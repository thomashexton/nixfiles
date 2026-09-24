{
  nixos.hxtn =
    { pkgs, ... }:
    let
      # Isolate Qt shared-memory keys from other desktop applications.
      runtime = (pkgs.steam.override { extraBwrapArgs = [ "--unshare-ipc" ]; }).run-free;
      swiftpoint = pkgs.stdenvNoCC.mkDerivation {
        pname = "swiftpoint-x1";
        version = "3.1.3.1";

        src = pkgs.fetchurl {
          url = "https://swiftpointdrivers.blob.core.windows.net/pro/beta/linux/Swiftpoint%20X1%20Control%20Panel%203.1.3.1-4c902f5d.tar.xz";
          hash = "sha256-XLwS5m/ArmtY1NCyrp1x40ylJt313+eR9HQ/q2myvOg=";
        };

        nativeBuildInputs = [ pkgs.makeWrapper ];
        dontConfigure = true;
        dontBuild = true;
        dontFixup = true;

        installPhase = ''
          runHook preInstall
          mkdir -p "$out/lib/swiftpoint-x1" "$out/bin" "$out/lib/udev/rules.d"
          cp -r . "$out/lib/swiftpoint-x1/"
          # Keep device access scoped to Swiftpoint, not every input device.
          grep -v 'KERNEL=="event\*"' 60-Swiftpoint.rules > "$out/lib/udev/rules.d/60-swiftpoint.rules"
          makeWrapper ${runtime}/bin/steam-run "$out/bin/swiftpoint-x1" \
            --chdir "$out/lib/swiftpoint-x1" \
            --unset QT_PLUGIN_PATH --unset QML2_IMPORT_PATH \
            --prefix LD_LIBRARY_PATH : "$out/lib/swiftpoint-x1/lib" \
            --add-flags "\"$out/lib/swiftpoint-x1/Swiftpoint X1 Control Panel\""
          mkdir -p "$out/share/applications"
          cp ${
            pkgs.makeDesktopItem {
              name = "swiftpoint-x1";
              desktopName = "Swiftpoint X1 Control Panel";
              exec = "swiftpoint-x1";
              icon = "input-mouse";
              categories = [
                "Settings"
                "HardwareSettings"
              ];
            }
          }/share/applications/* "$out/share/applications/"
          runHook postInstall
        '';

        meta = {
          description = "Swiftpoint mouse configuration software (experimental Linux release)";
          license = pkgs.lib.licenses.unfree;
          platforms = [ "x86_64-linux" ];
          mainProgram = "swiftpoint-x1";
        };
      };
    in
    {
      environment.systemPackages = [ swiftpoint ];
      services.udev.packages = [ swiftpoint ];
    };
}
