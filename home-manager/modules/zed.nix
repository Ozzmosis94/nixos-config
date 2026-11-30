{ config, pkgs, lib, ... }:
{
  options.my.programs.zed.enable = lib.mkEnableOption "Zed editor and its Nix tools";

  config = lib.mkIf config.my.programs.zed.enable {
    home.packages = with pkgs; [
      zed-editor
      nixd
      nixfmt
      package-version-server
    ];
  };
}
