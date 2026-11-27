{ config, inputs, ... }:

{
  flake.darwinConfigurations.macbook-pro = inputs.nix-darwin.lib.darwinSystem {
    modules = [
      config.darwin.base
      config.darwin.workstation
      (
        { ... }:
        {
          networking.hostName = "tjh-macbook-pro";
          networking.localHostName = "tjh-macbook-pro";
          networking.computerName = "TJH Macbook Pro";

          system.stateVersion = 5;
        }
      )
    ];
  };
}
