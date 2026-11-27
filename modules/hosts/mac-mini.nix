{ config, inputs, ... }:

{
  flake.darwinConfigurations.mac-mini = inputs.nix-darwin.lib.darwinSystem {
    modules = [
      config.darwin.base
      config.darwin.workstation
      config.darwin.personal
      (
        { ... }:
        {
          networking.hostName = "tjh-mac-mini";
          networking.localHostName = "tjh-mac-mini";
          networking.computerName = "TJH Mac mini";

          system.stateVersion = 5;
        }
      )
    ];
  };
}
