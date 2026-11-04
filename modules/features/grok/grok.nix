{
  home.workstation =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.unstable.grok-build
        pkgs.mcp-nixos
      ];
    };

  home.personal =
    { lib, pkgs, ... }:
    {
      # Converge nixos MCP onto PATH-based mcp-nixos (same server Codex uses).
      home.activation.grokMcpNixos = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        grok=${pkgs.unstable.grok-build}/bin/grok
        desired='mcp-nixos'
        current=$($grok mcp list --json 2>/dev/null | ${pkgs.jq}/bin/jq -r '
          (.servers // . // [])
          | if type == "object" then to_entries | map(.value + {name: .key}) else . end
          | map(select((.name // .server // "") == "nixos"))
          | .[0].command // empty
        ' || true)

        if [ "$current" != "$desired" ]; then
          $DRY_RUN_CMD $grok mcp remove nixos >/dev/null 2>&1 || true
          $DRY_RUN_CMD $grok mcp add nixos -- mcp-nixos
        fi
      '';
    };
}
