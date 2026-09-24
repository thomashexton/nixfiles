{ inputs, ... }:

{
  home.workstation =
    { pkgs, ... }:
    {
      home.packages = [ inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.twilight ];
    };
}
