{ inputs, ... }:

let
  unstable-overlay = _final: prev: {
    unstable = import inputs.nixpkgs-unstable {
      system = prev.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };
in
{
  darwin.base.nixpkgs.overlays = [ unstable-overlay ];
  # Linux already uses the rolling package set. Keep the alias for shared modules.
  nixos.base.nixpkgs.overlays = [ (final: _prev: { unstable = final; }) ];
}
