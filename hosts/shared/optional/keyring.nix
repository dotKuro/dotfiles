{
  # Secret Service for apps that store credentials, unlocked by the login password via PAM.
  services.gnome.gnome-keyring.enable = true;

  # Enabled by default together with the keyring, but only the secret storage is wanted here.
  services.gnome.gcr-ssh-agent.enable = false;
}
