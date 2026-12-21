{
  imports = [
    ./hardware-configuration.nix
    ./boot.nix

    ../shared/global

    ../shared/optional/android.nix
    ../shared/optional/audio.nix
    ../shared/optional/docker.nix
    ../shared/optional/fonts.nix
    ../shared/optional/hyprland.nix
    ../shared/optional/keyring.nix
    ../shared/optional/secrets.nix
    ../shared/optional/tailscale.nix

    ../shared/users/kuro
  ];

  networking.hostName = "cyriax";

  home-manager.users.kuro = import ../../home/kuro/cyriax.nix;

  virtualisation.docker.storageDriver = "btrfs";

  fileSystems."/home".neededForBoot = true;

  system.stateVersion = "25.11";
}
