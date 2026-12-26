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

  #stop niri-flake's generator
  programs.niri.config = null;

  #shared base niri config
  xdg.ConfigFile."niri/config.kdl".source = ./configs/config.kdl;
  
  #local device config. Seeds once, then is mutable and will not affect repo
  home.activation.seedNiriLocalConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e $HOME/.config/niri/local.kdl" ]; then
      mkdir -p "$HOME/.config/niri"
      install -m 644 ${./configs/local.kdl} "$HOME/.config/niri/local.kdl"
    fi
  '';
 }

  home.activation.seedNiriConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "$HOME/.config/niri/config.kdl" ]; then
      mkdir -p "$HOME/.config/niri"
      install -m 644 ${./config.kdl} "$HOME/.config/niri/config.kdl"
    fi
  '';
}
