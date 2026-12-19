{ config, pkgs, ... }:

let
  # Claude Desktop starts xdg-open (and so Chromium) with a PATH narrowed to system
  # dirs, without /etc/profiles/per-user/<user>/bin. Restore the user profile so
  # Chromium itself is found and can hand links (e.g. claude://) to user-installed apps.
  # It also passes CHROME_DESKTOP, which would make Chromium take Claude's window class.
  chromium = pkgs.writeShellScript "chromium-with-user-path" ''
    export PATH="${config.home.profileDirectory}/bin''${PATH:+:$PATH}"
    unset CHROME_DESKTOP
    exec ${config.programs.chromium.finalPackage}/bin/chromium "$@"
  '';
in

{
  programs.chromium = {
    enable = true;
    package = (pkgs.chromium.override { enableWideVine = true; });
    extensions = [
      { id = "nngceckbapebfimnlniiiahkandclblb"; } # bitwarden
    ];
  };

  # Shadow the packaged entry (Exec=chromium) with one that uses the wrapper above.
  xdg.dataFile."applications/chromium-browser.desktop".text = ''
    [Desktop Entry]
    Version=1.0
    Name=Chromium
    GenericName=Web Browser
    Comment=Access the Internet
    Exec=${chromium} %U
    StartupNotify=true
    StartupWMClass=chromium-browser
    Terminal=false
    Icon=chromium
    Type=Application
    Categories=Network;WebBrowser;
    MimeType=application/pdf;application/rdf+xml;application/rss+xml;application/xhtml+xml;application/xhtml_xml;application/xml;image/gif;image/jpeg;image/png;image/webp;text/html;text/xml;x-scheme-handler/http;x-scheme-handler/https;x-scheme-handler/chromium;
    Actions=new-window;new-private-window;

    [Desktop Action new-window]
    Name=New Window
    Exec=${chromium}

    [Desktop Action new-private-window]
    Name=New Incognito Window
    Exec=${chromium} --incognito
  '';
}
