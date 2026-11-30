{ config, pkgs, lib, ... }:
{
  options.my.programs.electron.enable = lib.mkEnableOption "Compatibility libraries for prebuilt Electron applications";

  config = lib.mkMerge [
    {
      nixpkgs.config.allowUnfree = true;
      environment.systemPackages = with pkgs; [
        curl
        lm_sensors
      ];
    }
    (lib.mkIf config.my.programs.electron.enable {
      # Support npm-distributed Electron and other prebuilt Linux binaries.
      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
          stdenv.cc.cc.lib
          glib
          gtk3
          nss
          nspr
          dbus
          atk
          at-spi2-core
          cups
          libdrm
          libgbm
          mesa
          expat
          libxkbcommon
          alsa-lib
          pango
          cairo
          libGL
          libx11
          libxcomposite
          libxdamage
          libxext
          libxfixes
          libxrandr
          libxcb
        ];
      };
    })
  ];
}
