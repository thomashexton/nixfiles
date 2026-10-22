{
  nixos.workstation =
    { pkgs, ... }:
    {
      services.lact.enable = false;

      environment.systemPackages = with pkgs; [
        mesa-demos
        vulkan-tools
      ];
    };
}
