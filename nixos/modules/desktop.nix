{ config, lib, ... }:
{
  options.my.desktop.kde.enable = lib.mkEnableOption "KDE Plasma desktop";

  config = lib.mkIf config.my.desktop.kde.enable {
    services.xserver.enable = true;
    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;

    services.xserver.xkb = {
      layout = "us,ru";
      variant = "";
    };

    services.printing.enable = true;
  };
}
