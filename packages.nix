{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    helium
    foot
    btop
    git
    # LAUNCHER_INSERT
  ];
}

