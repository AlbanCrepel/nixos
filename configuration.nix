{ config, pkgs, ... }:

{
  # Bootloader for Legacy BIOS
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/sda"; # CHANGE THIS if your drive is different
  # Bootloader for newer BIOS
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Paris"; # Set to your timezone

  # FRENCH KEYBOARD LAYOUT
  console.keyMap = "fr";
  services.xserver.xkb.layout = "fr";

  # Enable Flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Enable X11 and i3
  services.xserver = {
    enable = true;
    windowManager.i3.enable = true;
    displayManager.lightdm.enable = true;
  };

  # Define user "alban"
  users.users.alban = {
    isNormalUser = true;
    description = "Alban";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # System-wide fonts
  fonts.packages = with pkgs; [
    (nerdfonts.override { fonts = [ "JetBrainsMono" ]; })
  ];

  environment.systemPackages = with pkgs; [
    git vim wget curl
  ];

  system.stateVersion = "23.11";
}
