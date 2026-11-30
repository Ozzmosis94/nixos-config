{ config, pkgs, lib, ... }:
{
  options.my.programs.zed = {
    enable = lib.mkEnableOption "Zed editor and its Nix tools";
    proxy = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional proxy URL for Zed.";
    };
  };

  config = lib.mkIf config.my.programs.zed.enable {
    environment.systemPackages = with pkgs; [
      zed-editor
      nixd
      nixfmt
      package-version-server
    ];
  };
}
