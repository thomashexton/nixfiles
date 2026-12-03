{
  home.darwin = {
    programs.aerospace = {
      enable = true;
      launchd.enable = true;
      settings = {
        enable-normalization-flatten-containers = true;
        enable-normalization-opposite-orientation-for-nested-containers = true;
        automatically-unhide-macos-hidden-apps = true;
        accordion-padding = 360;
        default-root-container-layout = "tiles";
        default-root-container-orientation = "auto";
        key-mapping.preset = "qwerty";

        workspace-to-monitor-force-assignment = {
          "1" = "main";
          "2" = "main";
          "3" = "main";
          "4" = "main";
          "5" = "main";
          "6" = "secondary";
          "7" = "secondary";
          "8" = "secondary";
          "9" = "secondary";
          "0" = "main";
        };

        gaps = {
          inner.horizontal = 0;
          inner.vertical = 0;
          outer.left = 0;
          outer.bottom = 0;
          outer.top = 0;
          outer.right = 0;
        };

        mode = {
          main.binding = {
            "cmd-h" = [ ];
            "cmd-alt-h" = [ ];
            "alt-slash" = "layout tiles horizontal vertical";
            "alt-comma" = "layout accordion horizontal vertical";
            "alt-f" = "layout floating tiling";
            "alt-h" = "focus left";
            "alt-j" = "focus down";
            "alt-k" = "focus up";
            "alt-l" = "focus right";
            "alt-ctrl-h" = "move left";
            "alt-ctrl-j" = "move down";
            "alt-ctrl-k" = "move up";
            "alt-ctrl-l" = "move right";
            "alt-1" = "workspace 1";
            "alt-2" = "workspace 2";
            "alt-3" = "workspace 3";
            "alt-4" = "workspace 4";
            "alt-5" = "workspace 5";
            "alt-6" = "workspace 6";
            "alt-7" = "workspace 7";
            "alt-8" = "workspace 8";
            "alt-9" = "workspace 9";
            "alt-0" = "workspace 0";
            "alt-ctrl-1" = "move-node-to-workspace 1";
            "alt-ctrl-2" = "move-node-to-workspace 2";
            "alt-ctrl-3" = "move-node-to-workspace 3";
            "alt-ctrl-4" = "move-node-to-workspace 4";
            "alt-ctrl-5" = "move-node-to-workspace 5";
            "alt-ctrl-6" = "move-node-to-workspace 6";
            "alt-ctrl-7" = "move-node-to-workspace 7";
            "alt-ctrl-8" = "move-node-to-workspace 8";
            "alt-ctrl-9" = "move-node-to-workspace 9";
            "alt-ctrl-0" = "move-node-to-workspace 0";
            "alt-tab" = "workspace-back-and-forth";
            "alt-ctrl-tab" = "move-workspace-to-monitor --wrap-around next";
            "alt-ctrl-r" = "mode resize";
            "alt-ctrl-comma" = "mode service";
          };

          resize.binding = {
            h = "resize width -50";
            j = "resize height +50";
            k = "resize height -50";
            l = "resize width +50";
            b = "balance-sizes";
            enter = "mode main";
            esc = "mode main";
          };

          service.binding = {
            esc = [
              "reload-config"
              "mode main"
            ];
            r = [
              "flatten-workspace-tree"
              "mode main"
            ];
            f = [
              "layout floating tiling"
              "mode main"
            ];
            "alt-ctrl-h" = [
              "join-with left"
              "mode main"
            ];
            "alt-ctrl-j" = [
              "join-with down"
              "mode main"
            ];
            "alt-ctrl-k" = [
              "join-with up"
              "mode main"
            ];
            "alt-ctrl-l" = [
              "join-with right"
              "mode main"
            ];
          };
        };

        on-window-detected =
          let
            startup =
              { id, workspace }:
              {
                "if" = {
                  app-id = id;
                  during-aerospace-startup = true;
                };
                run = [ "move-node-to-workspace ${workspace}" ];
              };
            float = cond: {
              "if" = cond;
              run = [ "layout floating" ];
            };
          in
          map startup [
            {
              id = "company.thebrowser.Browser";
              workspace = "2";
            }
            {
              id = "org.alacritty";
              workspace = "4";
            }
            {
              id = "com.mitchellh.ghostty";
              workspace = "4";
            }
          ]
          ++ map float [
            { app-id = "com.1password.1password"; }
            { app-id = "us.zoom.xos"; }
            { app-id = "com.markvapps.metadatics"; }
            { app-id = "com.Illustrate.dBpoweramp-Music-Converter"; }
            {
              app-id = "md.obsidian";
              window-title-regex-substring = "^Settings - ";
            }
          ];
      };
    };
  };
}
