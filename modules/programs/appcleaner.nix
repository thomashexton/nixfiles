{
  darwin.workstation =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.appcleaner ];
    };
}
