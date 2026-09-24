{
  darwin.workstation =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        fd
        fzf
        gh
        lazygit
        neovim
        ripgrep
        stow
        tree-sitter
      ];
    };

  nixos.workstation =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        nodejs
        vim
        wget
      ];
    };

  home.personal =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.just ];
    };
}
