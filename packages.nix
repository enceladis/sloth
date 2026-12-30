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
    xfce.thunar
    pfetch-rs
    gh
    prismlauncher
    # LAUNCHER_INSERT
  ];
}
