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

  # Disable niri-flake's built-in generator
  programs.niri.config = null;
  stylix.targets.niri.enable = true;
  # stylix.targets._.enable = true; allows stylix to write colors to file to create consistant themeing

  # Shared base config: synced automatically from the repo on every rebuild
  xdg.configFile."niri/config.kdl".source = ./config.kdl;

  #wallpaper
  xdg.configFile."niri/mountain.jpg".source = ../assets/mountain.jpg;

  #waybar
  programs.waybar = {
    enable = true;
    style = builtins.readFile ./waybar/style.css;
  };
  xdg.configFile."waybar/config.jsonc".source = ./waybar/config.jsonc;

  #cursor
  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.vanilla-dmz;
    name = "Vanilla-DMZ";
    size = 24;
  };

  stylix.targets.zed.enable = true;
  programs.zed-editor = {
    enable = true;
    userSettings = {
      use_system_path_prompt = true;
      theme = "Base16 Stylix";
    };
  };

  programs.foot = {
    enable = true;
  };

  # Local device config: seeded once, then independantly mutable
  home.activation.seedNiriLocalConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "$HOME/.config/niri/local.kdl" ]; then
      mkdir -p "$HOME/.config/niri"
      install -m 644 ${./configs/local.kdl} "$HOME/.config/niri/local.kdl"
    fi
  '';
}
