{ pkgs, ... }:

let
  # Electron only looks for a keyring on desktops it knows, which Hyprland is not.
  # Wrapped instead of using the package's commandLineArgs, which would rebuild Element from source.
  element = pkgs.symlinkJoin {
    inherit (pkgs.element-desktop) name meta;
    paths = [ pkgs.element-desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/element-desktop --add-flags "--password-store=gnome-libsecret"
    '';
  };
in

{
  home.packages = [ element ];
}
