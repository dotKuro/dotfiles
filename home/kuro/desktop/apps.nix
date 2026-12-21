{ inputs, pkgs, ... }:

{
  programs = {
    kitty.enable = true;
    vscode.enable = true;
  };

  services = {
    tailscale-systray.enable = true;
  };

  home.sessionVariables.TERMINAL = "kitty";

  home.packages = with pkgs; [
    ausweisapp
    inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.default
    discord
    feh
    firefox
    glib # gio, which Electron apps such as Obsidian use to move files to the trash
    gparted
    guvcview
    jadx
    obsidian
    prismlauncher
    rpi-imager
    slack
    spotify
    sway-contrib.grimshot
    telegram-desktop
    usbutils
  ];
}
