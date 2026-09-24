{
  # The signed, self-updating cask supports op's desktop-app integration.
  # nix-darwin's GUI module conflicts with the bundle's App Management protection.
  darwin.personal.homebrew.casks = [ "1password" ];

  nixos.personal =
    { pkgs, ... }:
    {
      programs._1password-gui = {
        enable = true;
        package = pkgs.unstable._1password-gui;
      };
    };
}
