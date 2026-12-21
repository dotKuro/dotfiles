{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  keys = lib.mapAttrs (_: lib.toUpper) (import ../shared/tiling-keys.nix);

  # Idle inhibitor via logind instead of the Wayland idle-inhibit protocol.
  # The Wayland one is bound to the bar surface and is dropped as soon as the
  # bar is not visible (e.g. monitors power off), letting hypridle suspend.
  prevent-idle = pkgs.writeShellApplication {
    name = "prevent-idle";
    runtimeInputs = [ pkgs.systemd ];
    text = ''
      unit=prevent-idle
      active() { systemctl --user --quiet is-active "$unit"; }
      case "''${1:-status}" in
        toggle)
          if active; then
            systemctl --user stop "$unit"
          else
            systemd-run --user --quiet --collect --unit="$unit" \
              systemd-inhibit --what=idle:sleep --who=waybar --why="prevent idle" \
              sleep infinity
          fi
          ;;
        status)
          if active; then
            echo "{\"text\": \"<span color='#ff00ff'>󰈈</span>\", \"tooltip\": \"<span color='#ff00ff'>prevent idle</span>\", \"class\": \"activated\"}"
          else
            echo '{"text": "󰈈", "tooltip": "idle like normal", "class": "deactivated"}'
          fi
          ;;
      esac
    '';
  };
in

{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    systemd.enable = false;
    portalPackage = pkgs.xdg-desktop-portal-hyprland;
    settings = {
      config = {
        general = {
          layout = "master";
          border_size = 2;
          col.active_border = "rgb(00ffff)";
          gaps_in = 10;
          gaps_out = 15;
        };
        animations.enabled = true;
        input.kb_layout = "eu";
      };
      monitor = [
        {
          output = "DP-1";
          mode = "3840x2160";
          position = "0x0";
          scale = 1;
        }
        {
          output = "DP-2";
          mode = "3840x2160";
          position = "3840x0";
          scale = 1;
        }
      ];
    };
    extraConfig = ''
      local mod = "SUPER"

      hl.on("hyprland.start", function()
        hl.exec_cmd("waybar")
      end)

      -- Ignore maximize requests, so new windows tile instead of filling the screen.
      hl.window_rule({
        name = "suppress-maximize-events",
        match = { class = ".*" },
        suppress_event = "maximize",
      })

      -- Switch between master and monocle, keeping the focused window in front.
      local function toggle_layout()
        if hl.get_config("general.layout") == "master" then
          local window = hl.get_active_window()
          hl.config({ general = { layout = "monocle" } })
          if window then
            hl.dispatch(hl.dsp.focus({ window = window }))
          end
        else
          hl.config({ general = { layout = "master" } })
        end
      end

      hl.bind(mod .. " + ${keys.spawn}", hl.dsp.exec_cmd("${config.home.sessionVariables.TERMINAL}"))
      hl.bind(mod .. " + ${keys.launcher}", hl.dsp.exec_cmd("rofi -show drun"))
      hl.bind(mod .. " + ${keys.close}", hl.dsp.window.close())
      hl.bind(mod .. " + ${keys.focusNext}", hl.dsp.window.cycle_next({ tiled = true }))
      hl.bind(mod .. " + ${keys.focusPrev}", hl.dsp.window.cycle_next({ next = false, tiled = true }))
      hl.bind(mod .. " + L", hl.dsp.exec_cmd("hyprlock"))
      hl.bind(mod .. " + SHIFT + ${keys.focusNext}", hl.dsp.window.swap({ next = true }))
      hl.bind(mod .. " + SHIFT + ${keys.focusPrev}", hl.dsp.window.swap({ prev = true }))
      hl.bind(mod .. " + TAB", hl.dsp.focus({ monitor = "+1" }))
      hl.bind(mod .. " + SHIFT + TAB", hl.dsp.window.move({ monitor = "+1" }))
      hl.bind(mod .. " + ${keys.toggleLayout}", toggle_layout)
      hl.bind(mod .. " + ${keys.master}", hl.dsp.layout("focusmaster master"))
      hl.bind(mod .. " + SHIFT + ${keys.master}", hl.dsp.layout("swapwithmaster master"))

      -- Number row (keycodes 10-18) selects workspaces 1-9.
      for i = 1, 9 do
        local key = "code:" .. (9 + i)
        hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i, on_current_monitor = true }))
        hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
      end
    '';
  };

  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  services.hyprpaper = {
    enable = true;
    settings = {
      splash = false;
      wallpaper = [
        {
          monitor = "";
          path = "${inputs.wallpapers}/Quasar.png";
          fit_mode = "cover";
        }
      ];
    };
  };

  home.sessionVariables.NIXOS_OZONE_WL = "1";

  programs.waybar = {
    enable = true;
    settings = {
      statusBar = {
        layer = "top";
        position = "top";
        height = 33; # fixed, so modules that grow (voxtype recording) do not resize the bar

        modules-center = [ "hyprland/workspaces" ];
        modules-right = [
          "custom/idle_inhibitor"
          "pulseaudio"
          "network"
          "tray"
        ];
        modules-left = [ "clock" ];

        "hyprland/workspaces" = {
          format = "{icon}";
          format-icons = {
            active = "";
            default = "";
          };
          move-to-monitor = true;
          persistent-workspaces = {
            "*" = [
              1
              2
              3
              4
              5
            ];
          };
        };

        tray = {
          font-size = 18;
          spacing = 10;
        };

        network = {
          format-wifi = "󰤢";
          format-ethernet = "󰈀 ";
          format-disconnected = "󰤠 ";
          interval = 5;
          tooltip-format-ethernet = "connected - {ipaddr}";
          tooltip-format-wifi = "connected - {essid} ({signalStrength}%)";
        };

        pulseaudio = {
          format = "{icon:2}  {volume:3}%";
          format-muted = "<span color='#ff00ff'>  muted</span>";
          format-icons = [
            ""
            ""
            " "
          ];
          on-click = "pamixer --toggle-mute";
          on-scroll-up = "pamixer --increase 5";
          on-scroll-down = "pamixer --decrease 5";
        };

        "custom/idle_inhibitor" = {
          exec = "${lib.getExe prevent-idle} status";
          on-click = "${lib.getExe prevent-idle} toggle";
          return-type = "json";
          interval = 5;
        };

        clock = {
          format = "{:%H:%M:%S - %A %d.%b}";
          interval = 1;
          tooltip-format = "<tt>{calendar}</tt>";
          calendar = {
            format = {
              today = "<span color='#ff00ff'><b>{}</b></span>";
            };
          };
        };
      };
    };
    style = ''
      * {
        font-weight: 600;
        font-size: 18px;
      }

      #waybar {
        background: transparent;
      }

      .modules-center,
      .modules-right,
      .modules-left {
        background-color: #000000;
        border-radius: 6px;
        margin: 0 15px;
      }

      .modules-right,
      .modules-left {
        color: #00ffff;
      }

      #workspaces button {
        color: #333333;
        background: none;
      }

      #workspaces button:hover {
        background: inherit;
        box-shadow: inherit;
        text-shadow: inherit;
        outline: inherit;
        border: inherit;
      }

      #workspaces button.active {
        color: #00ffff;
      }

      #tray,
      #clock,
      #network,
      #pulseaudio,
      #custom-idle_inhibitor {
        padding: 0 10px;
      }

      #workspaces button,
      #network,
      #custom-idle_inhibitor {
        font-family: "Font Awesome 7 Free";
      }

      #pulseaudio,
      #clock {
        font-family: "Hack Nerd Font";
      }

    '';
  };

}
