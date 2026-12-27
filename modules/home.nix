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

  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };

  # Disable niri-flake's built-in generator
  programs.niri.config = null;

  # Shared base config: synced automatically from the repo on every rebuild
  xdg.configFile."niri/config.kdl".source = ./config.kdl;

  #wallpaper
  xdg.configFile."niri/wallpaper.jpg".source = ../assets/wallpaper.jpg;

  #waybar
  xdg.configFile."waybar/config.jsonc".source = ./waybar/config.jsonc;
  xdg.configFile."waybar/style.css".source = ./waybar/style.css;

  #cursor
  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.vanilla-dmz;
    name = "Vanilla-DMZ";
    size = 24;
  };

  # Local device config: seeded once, then independantly mutable
  home.activation.seedNiriLocalConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "$HOME/.config/niri/local.kdl" ]; then
      mkdir -p "$HOME/.config/niri"
      install -m 644 ${./configs/local.kdl} "$HOME/.config/niri/local.kdl"
    fi
  '';
}
