{
  nixos.workstation =
    { pkgs, ... }:
    {
      services.udev.packages = [ pkgs.vial ];
      environment.systemPackages = [ pkgs.vial ];
    };
}
