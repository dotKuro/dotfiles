{ config, ... }:

{
  programs.rofi = {
    enable = true;
    theme = ./rofi.rasi;
    settings = {
      font = "Hack Nerd Font Bold 15";
      show-icons = true;
      icon-theme = config.gtk.iconTheme.name;
      display-drun = " ";
      drun-display-format = "{name}";
    };
  };
}
