let
  managedSettings = ./managed-settings.json;
in
{
  darwin.workstation.system.activationScripts.claudeManagedSettings.text = ''
    /bin/mkdir -p "/Library/Application Support/ClaudeCode/managed-settings.d"
    /bin/ln -sfn ${managedSettings} "/Library/Application Support/ClaudeCode/managed-settings.d/10-nixfiles-attribution.json"
  '';

  nixos.workstation.environment.etc."claude-code/managed-settings.d/10-nixfiles-attribution.json".source =
    managedSettings;

  home.workstation =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.unstable.claude-code ];
    };
}
