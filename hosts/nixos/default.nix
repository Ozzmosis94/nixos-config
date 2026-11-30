{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../nixos/modules/storage-btrfs.nix
  ];

  my = {
    desktop.kde.enable = true;
    audio.enable = true;
    virtualization.enable = true;
    programs = {
      zed = {
        enable = true;
        proxy = "socks5h://localhost:1080";
      };
      codex.enable = true;
      electron.enable = true;
    };
  };

  environment.systemPackages = with pkgs; [
    firefox
    element-desktop
  ];

  networking.extraHosts = ''
    192.168.202.10 server.app.ru
    192.168.202.4 gate.synerget.ru
  '';

  virtualisation.docker.daemon.settings.insecure-registries = [
    "192.168.202.252:5012"
  ];
}
