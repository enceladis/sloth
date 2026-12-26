{ config, pkgs, ... }:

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

  # Niri Configuration
  programs.niri.settings = {
    spawn-at-startup = [
      { command = [ "swaybg" "-i" "${../assets/wallpaper.jpg}" "-m" "fill" ]; }
      { command = [ "waybar" ]; }
    ];

    layout = {
      gaps = 12;
      focus-ring = {
        enable = true;
        width = 2;
        active.color = "#7dd3fc";   # Soul-cyan glow
        inactive.color = "#1e293b"; # Deep Hallownest slate
      };
    };

    binds = with config.lib.niri.actions; {
      "Mod+Return".action = spawn "kitty";
      "Mod+Space".action = spawn "fuzzel";
      "Mod+I".action = spawn "nix-install-menu"; # Omarchy-style package installer
      "Mod+Q".action = close-window;
      "Mod+Shift+E".action = quit;
    };
  };
}
