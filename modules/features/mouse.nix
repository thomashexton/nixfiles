{
  nixos.workstation =
    { config, lib, ... }:

    {
      # X11 reads libinput settings; Plasma Wayland uses its own KWin defaults.
      services.libinput.mouse.accelProfile = "flat";

      environment.etc."xdg/kcminputrc" = lib.mkIf config.services.desktopManager.plasma6.enable {
        text = ''
          [Libinput][Defaults][Pointer]
          PointerAccelerationProfile=1
        '';
      };
    };
}
