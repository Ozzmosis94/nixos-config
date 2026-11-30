{ config, lib, pkgs, username, ... }:
{
  options.my.virtualization.enable = lib.mkEnableOption "Docker and Podman";

  config = lib.mkIf config.my.virtualization.enable {
    virtualisation.docker.enable = true;
    virtualisation.podman.enable = true;
    environment.systemPackages = [ pkgs.docker-compose ];
    users.users.${username}.extraGroups = [ "docker" ];
  };
}
