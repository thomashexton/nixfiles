{
  # The cask manages the current v2 app bundles and privileged services.
  darwin.workstation.homebrew.casks = [ "karabiner-elements" ];

  home.darwin =
    { config, ... }:
    {
      home.file.".config/karabiner/karabiner.json" = {
        force = true;
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixfiles/modules/features/karabiner/karabiner.json";
      };
    };
}
