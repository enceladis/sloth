{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    helium
    foot
    btop
    discord
    obsidian
    spotify
    zed-editor
    git
    # LAUNCHER_INSERT
  ];
}

