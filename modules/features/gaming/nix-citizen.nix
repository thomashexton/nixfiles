{ inputs, ... }:

{
  nixos.gaming = {
    imports = [ inputs.nix-citizen.nixosModules.default ];
    nix.settings.extra-substituters = [ "https://nix-citizen.cachix.org" ];
    nix.settings.extra-trusted-public-keys = [
      "nix-citizen.cachix.org-1:lPMkWc2X8XD4/7YPEEwXKKBg+SVbYTVrAaLA2wQTKCo="
    ];
  };
}
