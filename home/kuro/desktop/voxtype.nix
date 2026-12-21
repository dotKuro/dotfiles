{ lib, pkgs, ... }:

let
  voxtype = lib.getExe pkgs.voxtype-vulkan;
  model = "large-v3-turbo";
in

{
  # Push-to-talk dictation: hold F9, speak, release to type the text into the focused window.
  services.voxtype = {
    enable = true;
    package = pkgs.voxtype-vulkan;
    loadModels = [ model ];
    settings = {
      # Triggered via the Hyprland binds below instead.
      hotkey.enabled = false;
      whisper = {
        inherit model;
        language = [
          "de"
          "en"
        ];
      };
      audio.max_duration_secs = 300;
    };
  };

  # A single key without modifiers, so held modifiers can't turn typed text into shortcuts.
  wayland.windowManager.hyprland.extraConfig = ''
    hl.bind("F9", hl.dsp.exec_cmd("${voxtype} record start"))
    hl.bind("F9", hl.dsp.exec_cmd("${voxtype} record stop"), { release = true })
  '';

  # Recording indicator: a small mic while idle, a large pulsing pill while recording.
  programs.waybar = {
    settings.statusBar = {
      modules-right = lib.mkBefore [ "custom/voxtype" ];
      "custom/voxtype" = {
        exec = "${voxtype} status --follow --format json";
        return-type = "json";
        format = "{icon}";
        format-icons = {
          idle = "󰍬";
          recording = "󰍬 REC";
          transcribing = "󰔟 …";
          stopped = "󰍭";
        };
        tooltip = true;
      };
    };
    style = ''
      #custom-voxtype {
        font-family: "Hack Nerd Font";
        padding: 0 10px;
      }

      #custom-voxtype.stopped {
        color: #333333;
      }

      #custom-voxtype.recording,
      #custom-voxtype.transcribing {
        font-size: 22px;
        padding: 0 18px;
        border-radius: 6px;
      }

      #custom-voxtype.recording {
        color: #000000;
        background-color: #ff00ff;
        animation: voxtype-pulse 1s ease-in-out infinite;
      }

      #custom-voxtype.transcribing {
        color: #ff00ff;
      }

      @keyframes voxtype-pulse {
        0% { background-color: #ff00ff; }
        50% { background-color: #800080; }
        100% { background-color: #ff00ff; }
      }
    '';
  };
}
