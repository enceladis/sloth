{ config, pkgs, userName, ... }:

let
  nix-install-menu = pkgs.writeShellScriptBin "nix-install-menu" ''
    REPO_DIR="$HOME/nixos-config"
    PKG_FILE="$REPO_DIR/packages.nix"

    # Prompt for package name via Fuzzel
    PKG=$(${pkgs.fuzzel}/bin/fuzzel --dmenu -p "   Install Nix Package: ")
    [ -z "$PKG" ] && exit 0

    # Verify package exists in nixpkgs before adding
    ${pkgs.libnotify}/bin/notify-send "NixOS" "Searching for $PKG..."
    if ! nix search nixpkgs "^$PKG$" --json | grep -q "$PKG"; then
      ${pkgs.libnotify}/bin/notify-send -u critical "NixOS" "Package '$PKG' not found!"
      exit 1
    fi

    # Insert package above the # LAUNCHER_INSERT marker
    sed -i "s/# LAUNCHER_INSERT/  $PKG\n    # LAUNCHER_INSERT/" "$PKG_FILE"

    # Rebuild system inside a floating Kitty terminal so you can enter sudo password & watch progress
    ${pkgs.foot}/bin/foot --title "NixOS Package Installer" -e bash -c "
      echo 'Installing $PKG...'
      sudo nixos-rebuild switch --flake $REPO_DIR#\$(hostname)
      echo 'Done! Press Enter to close.'
      read
    "
  '';
in
{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    extra-substituters = [ "https://vicinae.cachix.org" ];
    extra-trusted-public-keys = [
      "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
    ];
  };

  # Ryzen & NVIDIA shared setup
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
  };
  hardware.cpu.amd.updateMicrocode = true;

  # Enable Niri & login manager
  programs.niri.package = pkgs.niri;
  programs.niri.enable = true;
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  programs.dconf.enable = true;

  # Audio & Networking
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  networking.networkmanager.enable = true;

  # Include our custom launcher script globally
  environment.systemPackages = [ nix-install-menu ];

  # auto theme bc im lazy
  stylix = {
    enable = true;
    image = ../assets/mountain.jpg;
    polarity = "dark";
    iconTheme = {
      enable = true;
      package = pkgs.papirus-icon-theme;
      dark = "Papirus-Dark";
      light = "Papirus-Light";
    };
  };

  #zsh
  programs.zsh.enable = true;
  users.users.${userName}.shell = pkgs.zsh;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
    config = {
      commom.default = [ "gtk" ];
      niri = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      };
    };
  };
}
