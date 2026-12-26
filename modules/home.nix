{ config, pkgs, lib, ... }:

{
  home.stateVersion = "24.11";

  home.packages = with pkgs; [
    swaybg
    fuzzel
    waybar
    libnotify
    nerd-fonts.jetbrains-mono
  ];

  # Hollow Knight Dark Theme for GTK apps
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };
  programs.niri.config = null;

  home.activation.seedNiriConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "$HOME/.config/niri/config.kdl" ]; then
      mkdir -p "$HOME/.config/niri"
      install -m 644 ${./config.kdl} "$HOME/.config/niri/config.kdl"
    fi
  '';
}
