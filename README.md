# Personal config from scratch (NixOS + i3)

> I wanted to go with NixOS + Noctalia (+ Niri, at least wanted to try it) but this setup is dedicated to revive an old laptop, so I switched to NixOS + i3 

## Mount ISO on USB

```bash
diskutil list
diskutil unmountDisk /dev/disk5
sudo dd if=/Users/<USERNAME>/Downloads/<LINUX_DISTRIBUTION>.iso of=/dev/rdisk5 bs=1m
diskutil eject /dev/disk5
```

## Setup

Press `DEL/F12` to enter BIOS on startup, then run:

```bash
sudo -i
loadkeys fr
````

### Partition

```bash
# 1. Wipe and repartition with MBR (older BIOS):
parted /dev/sda -- mklabel msdos
parted /dev/sda -- mkpart primary ext4 1MB -4GB
parted /dev/sda -- mkpart primary linux-swap -4GB 100%
parted /dev/sda -- set 1 boot on


# 1.alt: Newer BIOS
#parted /dev/sda -- mklabel gpt
#parted /dev/sda -- mkpart root ext4 512MB -4GB
#parted /dev/sda -- mkpart swap linux-swap -4GB 100%
#parted /dev/sda -- mkpart ESP fat32 1MB 512MB
#parted /dev/sda -- set 3 esp on
#mkfs.fat -F 32 -n boot /dev/sda3

mkdir -p /mnt

# 2. Format:
mkfs.ext4 -L nixos /dev/sda1
mkswap -L swap /dev/sda2

# 3. Mount:
mount /dev/sda1 /mnt
swapon /dev/sda2
```

### Init config

```bash
nixos-generate-config --root /mnt
cd /mnt/etc && mv nixos nixos.bak
git clone <GIT_REPO> # && rm -rf <REPO_FOLDER>/.git
mv nixos.bak/hardware-configuration.nix <REPO_FOLDER>/

#boot.loader.grub.enable = true;
#boot.loader.grub.device = "/dev/sda";
#boot.loader.grub.useOSProber = false;

#boot.loader.systemd-boot.enable = lib.mkForce false;
#boot.loader.grub.enable = lib.mkForce true;
#boot.loader.grub.device = "/dev/sda";

nixos-enter --root /mnt -c 'passwd alban'


# Get Wallpaper
sudo mkdir -p /mnt/home/alban/Pictures
sudo curl -L "https://media.idownloadblog.com/wp-content/uploads/2016/06/macOS-Sierra-Wallpaper-Macbook-Wallpaper.jpg" -o /mnt/home/alban/Pictures/wallpaper.jpg
sudo chown -R 1000:100 /mnt/home/alban

# Add to Git (Flakes REQUIRE this)
#cd /mnt/etc/nixos
#sudo git add flake.nix configuration.nix home.nix hardware-configuration.nix

# Install
sudo nixos-install --flake .#nixos

sudo reboot
```

## Make changes in the future

In NixOS' folder, run:

```bash
git add .
sudo nixos-rebuild switch --flake .#nixos
```

## Keybindings

Keybindings to remember on first boot:
- `Super + Enter`: Opens Terminal
- `Super + d`: Opens Rofi App Launcher
- `Super + Shift + q`: Close window

## Connect to WIFI

```bash
nmcli dev wifi connect <network> password <password>
```
